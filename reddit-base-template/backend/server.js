require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { Pool } = require('pg');

const app = express();
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const JWT_SECRET = process.env.JWT_SECRET || 'dev_secret';

app.use(cors());
app.use(express.json());

// Middleware de autenticação JWT opcional/obrigatória
function authRequired(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Token ausente' });
  try {
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch {
    res.status(401).json({ error: 'Token inválido' });
  }
}

// ============================================================================
// AUTH: Cadastro e Login
// ============================================================================
app.post('/api/auth/register', async (req, res) => {
  const { username, email, password } = req.body;
  if (!username || !email || !password) {
    return res.status(400).json({ error: 'Campos obrigatórios: username, email, password' });
  }
  try {
    const hash = await bcrypt.hash(password, 10);
    const { rows } = await pool.query(
      `INSERT INTO users (username, email, password_hash)
       VALUES ($1, $2, $3)
       RETURNING id, username, email, karma, created_at`,
      [username.trim(), email.trim().toLowerCase(), hash]
    );
    const token = jwt.sign({ id: rows[0].id, username: rows[0].username }, JWT_SECRET, { expiresIn: '7d' });
    res.status(201).json({ user: rows[0], token });
  } catch (err) {
    res.status(400).json({ error: 'Usuário ou e-mail já cadastrado', detail: err.message });
  }
});

app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body;
  const { rows } = await pool.query('SELECT * FROM users WHERE email = $1', [String(email).toLowerCase()]);
  const user = rows[0];
  if (!user || !(await bcrypt.compare(password, user.password_hash))) {
    return res.status(401).json({ error: 'Credenciais inválidas' });
  }
  const token = jwt.sign({ id: user.id, username: user.username }, JWT_SECRET, { expiresIn: '7d' });
  res.json({ user: { id: user.id, username: user.username, karma: user.karma }, token });
});

// ============================================================================
// COMMUNITIES: Listar, Ver detalhes, Entrar/Sair
// ============================================================================
app.get('/api/communities', async (_req, res) => {
  const { rows } = await pool.query(
    'SELECT id, slug, name, description, rules, member_count FROM communities ORDER BY member_count DESC'
  );
  res.json(rows);
});

app.get('/api/communities/:slug', async (req, res) => {
  const { rows } = await pool.query('SELECT * FROM communities WHERE slug = $1', [req.params.slug]);
  if (!rows[0]) return res.status(404).json({ error: 'Comunidade não encontrada' });
  res.json(rows[0]);
});

app.post('/api/communities/:id/join', authRequired, async (req, res) => {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const existing = await client.query(
      'SELECT 1 FROM community_members WHERE user_id = $1 AND community_id = $2',
      [req.user.id, req.params.id]
    );
    if (existing.rowCount > 0) {
      await client.query('DELETE FROM community_members WHERE user_id = $1 AND community_id = $2', [req.user.id, req.params.id]);
      await client.query('UPDATE communities SET member_count = GREATEST(member_count - 1, 0) WHERE id = $1', [req.params.id]);
      await client.query('COMMIT');
      return res.json({ joined: false });
    }
    await client.query('INSERT INTO community_members (user_id, community_id) VALUES ($1, $2)', [req.user.id, req.params.id]);
    await client.query('UPDATE communities SET member_count = member_count + 1 WHERE id = $1', [req.params.id]);
    await client.query('COMMIT');
    res.json({ joined: true });
  } catch (err) {
    await client.query('ROLLBACK');
    res.status(500).json({ error: err.message });
  } finally {
    client.release();
  }
});

// ============================================================================
// POSTS: Feed (hot | new | top), Busca, Detalhe e Criação
// ============================================================================
app.get('/api/posts', async (req, res) => {
  const { sort = 'hot', community, q } = req.query;
  const orderBy =
    sort === 'new' ? 'created_at DESC' :
    sort === 'top' ? 'score DESC, created_at DESC' :
    'hot_rank DESC';

  const params = [];
  const where = ['1=1'];
  if (community) {
    params.push(community);
    where.push(`community_slug = $${params.length}`);
  }
  if (q) {
    params.push(`%${q}%`);
    where.push(`(title ILIKE $${params.length} OR content ILIKE $${params.length})`);
  }

  const sql = `SELECT * FROM v_posts_hot WHERE ${where.join(' AND ')} ORDER BY ${orderBy} LIMIT 50`;
  const { rows } = await pool.query(sql, params);
  res.json(rows);
});

app.get('/api/posts/:id', async (req, res) => {
  const postRes = await pool.query('SELECT * FROM v_posts_hot WHERE id = $1', [req.params.id]);
  if (!postRes.rows[0]) return res.status(404).json({ error: 'Post não encontrado' });

  const commentsRes = await pool.query(
    `SELECT c.*, u.username AS author_username
     FROM comments c
     LEFT JOIN users u ON u.id = c.author_id
     WHERE c.post_id = $1
     ORDER BY c.score DESC, c.created_at ASC`,
    [req.params.id]
  );

  // Montar árvore de comentários em O(n)
  const map = new Map();
  const roots = [];
  for (const row of commentsRes.rows) {
    map.set(row.id, { ...row, replies: [] });
  }
  for (const node of map.values()) {
    if (node.parent_id && map.has(node.parent_id)) {
      map.get(node.parent_id).replies.push(node);
    } else {
      roots.push(node);
    }
  }

  res.json({ post: postRes.rows[0], comments: roots });
});

app.post('/api/posts', authRequired, async (req, res) => {
  const { community_id, title, content = '', post_type = 'text', media_url = '', flair = '' } = req.body;
  if (!community_id || !title) {
    return res.status(400).json({ error: 'community_id e title são obrigatórios' });
  }
  const { rows } = await pool.query(
    `INSERT INTO posts (community_id, author_id, title, content, post_type, media_url, flair)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     RETURNING *`,
    [community_id, req.user.id, title.trim(), content, post_type, media_url, flair]
  );
  res.status(201).json(rows[0]);
});

// ============================================================================
// COMMENTS: Criar comentário raiz ou resposta aninhada
// ============================================================================
app.post('/api/posts/:id/comments', authRequired, async (req, res) => {
  const { content, parent_id = null } = req.body;
  if (!content || !content.trim()) {
    return res.status(400).json({ error: 'Conteúdo obrigatório' });
  }
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    let depth = 0;
    if (parent_id) {
      const parent = await client.query('SELECT depth FROM comments WHERE id = $1 AND post_id = $2', [parent_id, req.params.id]);
      if (!parent.rows[0]) {
        await client.query('ROLLBACK');
        return res.status(404).json({ error: 'Comentário pai não encontrado' });
      }
      depth = parent.rows[0].depth + 1;
    }
    const { rows } = await client.query(
      `INSERT INTO comments (post_id, author_id, parent_id, content, depth)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [req.params.id, req.user.id, parent_id, content.trim(), depth]
    );
    await client.query('UPDATE posts SET comment_count = comment_count + 1 WHERE id = $1', [req.params.id]);
    await client.query('COMMIT');
    res.status(201).json(rows[0]);
  } catch (err) {
    await client.query('ROLLBACK');
    res.status(500).json({ error: err.message });
  } finally {
    client.release();
  }
});

// ============================================================================
// VOTES: Upvote / Downvote (toggle e inversão) em Posts e Comentários
// ============================================================================
app.post('/api/votes', authRequired, async (req, res) => {
  const { target_type, target_id, value } = req.body;
  if (!['post', 'comment'].includes(target_type) || ![1, -1].includes(value)) {
    return res.status(400).json({ error: 'Parâmetros inválidos' });
  }
  const table = target_type === 'post' ? 'posts' : 'comments';
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const prev = await client.query(
      'SELECT id, value FROM votes WHERE user_id = $1 AND target_type = $2 AND target_id = $3',
      [req.user.id, target_type, target_id]
    );
    let delta = value;
    let userVote = value;
    if (prev.rows[0]) {
      if (prev.rows[0].value === value) {
        // Remover voto
        await client.query('DELETE FROM votes WHERE id = $1', [prev.rows[0].id]);
        delta = -value;
        userVote = 0;
      } else {
        // Inverter voto (-1 -> +1 ou +1 -> -1)
        await client.query('UPDATE votes SET value = $1 WHERE id = $2', [value, prev.rows[0].id]);
        delta = value * 2;
      }
    } else {
      await client.query(
        'INSERT INTO votes (user_id, target_type, target_id, value) VALUES ($1, $2, $3, $4)',
        [req.user.id, target_type, target_id, value]
      );
    }
    const updated = await client.query(
      `UPDATE ${table} SET score = score + $1 WHERE id = $2 RETURNING score`,
      [delta, target_id]
    );
    await client.query('COMMIT');
    res.json({ score: updated.rows[0]?.score ?? 0, userVote });
  } catch (err) {
    await client.query('ROLLBACK');
    res.status(500).json({ error: err.message });
  } finally {
    client.release();
  }
});

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => console.log(`API estilo Reddit rodando na porta ${PORT}`));
