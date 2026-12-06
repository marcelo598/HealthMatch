const express = require('express');
const cors = require('cors');
const path = require('path');
const db = require('./db');

const app = express();

// Tabela dos pedidos de redefinição de senha (criada sozinha, se não existir)
db.query(`
    CREATE TABLE IF NOT EXISTS redefinicao_senha (
        id SERIAL PRIMARY KEY,
        id_usuario INTEGER NOT NULL,
        token_hash TEXT NOT NULL,
        expira_em TIMESTAMPTZ NOT NULL,
        usado BOOLEAN NOT NULL DEFAULT FALSE,
        criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
`)
    .then(() => db.query('CREATE INDEX IF NOT EXISTS idx_redefinicao_token ON redefinicao_senha (token_hash)'))
    .catch((erro) => console.log('Erro ao criar a tabela redefinicao_senha:', erro));

app.use(cors());
app.use(express.json());

// API
app.use('/usuarios', require('./usuarios'));
app.use('/planos', require('./planos'));

// TESTE
app.get('/api', (req, res) => {
    res.send('API HealthMatch funcionando!');
});

// SITE (pasta public: index.html, home.html, imagens)
app.use(express.static(path.join(__dirname, '..', 'public')));

app.get('/', (req, res) => {
    res.redirect('/home.html');
});

// O Render define a porta pela variável PORT
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log('Servidor rodando na porta ' + PORT);
});