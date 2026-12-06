const db = require('./db');

// Devolve os planos no mesmo formato que o home.html já usa:
// { nome, operadora, coberturas, local, telefone, link, fonte, observacao,
//   minimos: [10 valores], maximos: [10 valores] }
exports.listarPlanos = async (req, res) => {
    try {
        const resultado = await db.query(`
            SELECT
                p.id_plano,
                p.nome_plano AS nome,
                p.operadora,
                p.coberturas,
                p.local,
                p.telefone,
                p.link,
                p.fonte,
                p.observacao,
                json_agg(pp.preco_min ORDER BY pp.faixa_etaria) AS minimos,
                json_agg(pp.preco_max ORDER BY pp.faixa_etaria) AS maximos
            FROM planos p
            JOIN precos_plano pp ON pp.id_plano = p.id_plano
            GROUP BY p.id_plano
            ORDER BY p.id_plano
        `);

        res.json(resultado.rows);
    } catch (erro) {
        console.log('Erro ao listar planos:', erro);
        res.status(500).json({ erro: 'Erro ao listar planos' });
    }
};