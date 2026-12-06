const bcrypt = require('bcrypt');
const crypto = require('crypto');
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
// ENVIO DE E-MAIL (Brevo, por HTTPS)
// O plano grátis do Render bloqueia SMTP, por isso usamos a API.
// =========================
async function enviarEmail({ para, assunto, html }) {
    const chave = process.env.BREVO_API_KEY;
    const remetente = process.env.MAIL_FROM;

    if (!chave || !remetente) {
        console.log('E-mail NÃO configurado (BREVO_API_KEY / MAIL_FROM). Destinatário:', para);
        return false;
    }

    const resposta = await fetch('https://api.brevo.com/v3/smtp/email', {
        method: 'POST',
        headers: {
            accept: 'application/json',
            'api-key': chave,
            'content-type': 'application/json'
        },
        body: JSON.stringify({
            sender: { name: 'HealthMatch', email: remetente },
            to: [{ email: para }],
            subject: assunto,
            htmlContent: html
        })
    });

    const corpo = await resposta.text();

    if (!resposta.ok) {
        console.log('Erro ao enviar e-mail:', resposta.status, corpo);
        return false;
    }

    console.log('E-mail aceito pelo Brevo:', resposta.status, corpo);
    return true;
}

// mostra só o começo do e-mail nos logs (ex.: ma***@gmail.com)
function mascararEmail(email) {
    const [usuario, dominio] = String(email).split('@');
    return (usuario || '').slice(0, 2) + '***@' + (dominio || '');
}

function urlDoSite(req) {
    if (process.env.SITE_URL) {
        return process.env.SITE_URL.replace(/\/+$/, '');
    }
    const protocolo = req.headers['x-forwarded-proto'] || req.protocol;
    return protocolo + '://' + req.get('host');
}

function hashDoToken(token) {
    return crypto.createHash('sha256').update(token).digest('hex');
}

// =========================
// RECUPERAÇÃO DE SENHA - PASSO 1
// Gera um link com validade de 30 minutos e envia por e-mail.
// A resposta é sempre a mesma, exista o e-mail ou não.
// =========================
exports.recuperarSenha = async (req, res) => {
    const email = (req.body.email || '').trim().toLowerCase();

    if (!email) {
        return res.status(400).json({ erro: 'Email é obrigatório' });
    }

    const mensagem =
        'Se o e-mail estiver cadastrado, enviamos as instruções para redefinir a senha. ' +
        'Verifique também a caixa de spam.';

    try {
        const resultado = await db.query(
            'SELECT id_usuario, nome FROM usuarios WHERE email = $1',
            [email]
        );

        console.log('Recuperação de senha pedida para', mascararEmail(email), '- conta encontrada:', resultado.rows.length > 0);

        if (resultado.rows.length > 0) {
            const usuario = resultado.rows[0];

            // o token vai por e-mail; no banco fica só o hash dele
            const token = crypto.randomBytes(32).toString('hex');

            // invalida pedidos anteriores ainda abertos
            await db.query(
                'UPDATE redefinicao_senha SET usado = TRUE WHERE id_usuario = $1 AND usado = FALSE',
                [usuario.id_usuario]
            );

            await db.query(
                `INSERT INTO redefinicao_senha (id_usuario, token_hash, expira_em)
                 VALUES ($1, $2, NOW() + INTERVAL '30 minutes')`,
                [usuario.id_usuario, hashDoToken(token)]
            );

            const link = urlDoSite(req) + '/redefinir-senha.html?token=' + token;

            if (!process.env.BREVO_API_KEY) {
                // só para testes locais, sem serviço de e-mail
                console.log('Link de redefinição (modo teste):', link);
            }

            console.log('Token criado, enviando e-mail para', mascararEmail(email));

            const primeiroNome = String(usuario.nome || '').split(' ')[0] || 'tudo bem';

            // sem "await": o tempo de resposta não revela se o e-mail existe
            enviarEmail({
                para: email,
                assunto: 'HealthMatch - redefinição de senha',
                html:
                    '<div style="font-family:Arial,sans-serif;max-width:480px;margin:auto;color:#10261f">' +
                    '<h2 style="color:#0f4d3a">Redefinir senha</h2>' +
                    '<p>Olá, ' + primeiroNome + '!</p>' +
                    '<p>Recebemos um pedido para redefinir a senha da sua conta HealthMatch. ' +
                    'Clique no botão abaixo para criar uma nova senha. O link vale por 30 minutos.</p>' +
                    '<p style="margin:28px 0"><a href="' + link + '" ' +
                    'style="background:#0f4d3a;color:#fff;padding:14px 26px;border-radius:999px;text-decoration:none;font-weight:bold">' +
                    'Criar nova senha</a></p>' +
                    '<p style="font-size:13px;color:#5b6b64">Se você não pediu isso, ignore este e-mail: sua senha continua a mesma.</p>' +
                    '</div>'
            }).catch((erro) => console.log('Falha ao enviar e-mail:', erro));
        }

        res.json({ mensagem });
    } catch (erro) {
        console.log('Erro na recuperação de senha:', erro);
        res.status(500).json({ erro: 'Erro ao recuperar senha' });
    }
};

// =========================
// RECUPERAÇÃO DE SENHA - PASSO 2
// Recebe o token do link e a nova senha.
// =========================
exports.redefinirSenha = async (req, res) => {
    const { token, senha } = req.body;

    if (!token || !senha) {
        return res.status(400).json({ erro: 'Token e nova senha são obrigatórios' });
    }

    if (String(senha).length < 6) {
        return res.status(400).json({ erro: 'A senha deve ter pelo menos 6 caracteres' });
    }

    const cliente = await db.connect();

    try {
        await cliente.query('BEGIN');

        // "consome" o token: só funciona uma vez e dentro do prazo
        const pedido = await cliente.query(
            `UPDATE redefinicao_senha
                SET usado = TRUE
              WHERE token_hash = $1 AND usado = FALSE AND expira_em > NOW()
          RETURNING id_usuario`,
            [hashDoToken(String(token))]
        );

        if (pedido.rows.length === 0) {
            await cliente.query('ROLLBACK');
            return res.status(400).json({
                erro: 'Link inválido ou expirado. Peça uma nova recuperação de senha.'
            });
        }

        const senhaHash = await bcrypt.hash(senha, 10);

        await cliente.query(
            'UPDATE usuarios SET senha_hash = $1 WHERE id_usuario = $2',
            [senhaHash, pedido.rows[0].id_usuario]
        );

        await cliente.query('COMMIT');

        res.json({ mensagem: 'Senha alterada com sucesso! Faça login com a nova senha.' });
    } catch (erro) {
        await cliente.query('ROLLBACK').catch(() => {});
        console.log('Erro ao redefinir senha:', erro);
        res.status(500).json({ erro: 'Erro ao redefinir senha' });
    } finally {
        cliente.release();
    }
};