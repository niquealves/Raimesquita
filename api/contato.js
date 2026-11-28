module.exports = (req, res) => {
  // Configuração de CORS para permitir requisições do seu próprio frontend
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  // Se for uma requisição de verificação (OPTIONS), apenas responde OK
  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }

  // Aceita apenas requisições POST
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Método não permitido. Use POST.' });
  }

  // Pega os dados enviados pelo frontend
  const { nome, email, telefone, mensagem } = req.body || {};

  // Validação básica
  if (!nome || !telefone || !mensagem) {
    return res.status(400).json({ error: 'Por favor, preencha nome, telefone e mensagem.' });
  }

  // No futuro, você pode integrar aqui o envio de e-mail (Resend, Nodemailer) 
  // ou salvar no banco (Supabase, MongoDB). Por enquanto, apenas logamos no console.
  console.log('📬 Novo contato recebido:', { nome, email, telefone, mensagem });

  // Resposta de sucesso
  return res.status(200).json({ 
    success: true, 
    message: 'Mensagem recebida com sucesso! Entraremos em contato.' 
  });
};
