const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();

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