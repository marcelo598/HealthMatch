const express = require('express');
const router = express.Router();
const usuariosController = require('./controllers');

router.post('/', usuariosController.cadastrarUsuario);
router.post('/login', usuariosController.loginUsuario);
router.post('/recuperar-senha', usuariosController.recuperarSenha);
router.post('/redefinir-senha', usuariosController.redefinirSenha);

module.exports = router;