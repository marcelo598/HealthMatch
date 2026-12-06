const bcrypt = require('bcrypt');
const db = require('./db');

// =========================
// CADASTRAR USUÁRIO
// =========================
exports.cadastrarUsuario = async (req, res) => {
    const { nome, senha, aceite_lgpd } = req.body;
    const email = (req.body.email || '').trim().toLowerCase();

    if (!nome || !email || !senha) {
        return res.status(400).json({ erro: 'Nome, email e senha são obrigatórios' });
    }

    if (!aceite_lgpd) {
        return res.status(400).json({ erro: 'É necessário aceitar os termos de privacidade' });
    }

    try {
        const existe = await db.query(
            'SELECT 1 FROM usuarios WHERE email = $1',
            [email]
        );

        if (existe.rows.length > 0) {
            return res.status(409).json({ erro: 'Este email já está cadastrado' });
        }

        // a senha nunca é salva pura: só o hash
        const senhaHash = await bcrypt.hash(senha, 10);

        const resultado = await db.query(
            `INSERT INTO usuarios (nome, email, senha_hash, aceite_lgpd)
             VALUES ($1, $2, $3, $4)
             RETURNING id_usuario, nome, email`,
            [nome, email, senhaHash, true]
        );

        res.status(201).json({
            mensagem: 'Usuário cadastrado com sucesso',
            usuario: resultado.rows[0]
        });
    } catch (erro) {
        console.log('Erro ao cadastrar usuário:', erro);
        res.status(500).json({ erro: 'Erro ao cadastrar usuário' });
    }
};

// =========================
// LOGIN
// =========================
exports.loginUsuario = async (req, res) => {
    const { senha } = req.body;
    const email = (req.body.email || '').trim().toLowerCase();

    if (!email || !senha) {
        return res.status(400).json({ erro: 'Email e senha são obrigatórios' });
    }

    try {
        const resultado = await db.query(
            'SELECT id_usuario, nome, email, senha_hash FROM usuarios WHERE email = $1',
            [email]
        );

        // mesma mensagem para "email não existe" e "senha errada"
        const erroLogin = { erro: 'E-mail ou senha incorretos.' };

        if (resultado.rows.length === 0) {
            return res.status(401).json(erroLogin);
        }

        const usuario = resultado.rows[0];
        const senhaOk = await bcrypt.compare(senha, usuario.senha_hash);

        if (!senhaOk) {
            return res.status(401).json(erroLogin);
        }

        res.json({
            mensagem: 'Login realizado com sucesso',
            usuario: {
                id_usuario: usuario.id_usuario,
                nome: usuario.nome,
                email: usuario.email
            }
        });
    } catch (erro) {
        console.log('Erro ao realizar login:', erro);
        res.status(500).json({ erro: 'Erro ao realizar login' });
    }
};

// =========================
// RECUPERAÇÃO DE SENHA
// (por enquanto só confirma que o email existe)
// =========================
exports.recuperarSenha = async (req, res) => {
    const email = (req.body.email || '').trim().toLowerCase();

    if (!email) {
        return res.status(400).json({ erro: 'Email é obrigatório' });
    }

    try {
        const resultado = await db.query(
            'SELECT id_usuario FROM usuarios WHERE email = $1',
            [email]
        );

        if (resultado.rows.length === 0) {
            return res.status(404).json({ erro: 'Email não encontrado' });
        }

        res.json({ mensagem: 'Email encontrado. Agora podemos criar a nova senha.' });
    } catch (erro) {
        console.log('Erro ao buscar usuário:', erro);
        res.status(500).json({ erro: 'Erro ao buscar usuário' });
    }
};