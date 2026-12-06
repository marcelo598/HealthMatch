const { Pool } = require('pg');

// No Render: usa a variável DATABASE_URL (definida no painel).
// No seu PC: usa o PostgreSQL local, como antes.
const db = process.env.DATABASE_URL
    ? new Pool({
          connectionString: process.env.DATABASE_URL,
          ssl: { rejectUnauthorized: false }
      })
    : new Pool({
          host: 'localhost',
          port: 5432,
          user: 'postgres',
          password: process.env.DB_PASSWORD || 'marcelo',
          database: 'healthmatch'
      });

db.connect()
    .then((client) => {
        console.log('Banco PostgreSQL conectado!');
        client.release();
    })
    .catch((erro) => {
        console.log('Erro ao conectar ao PostgreSQL:', erro);
    });

module.exports = db;