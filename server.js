const http = require('http');
const fs = require('fs');
const path = require('path');

const mimeTypes = {
  '.html': 'text/html',
  '.css': 'text/css',
  '.js': 'application/javascript',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.mp4': 'video/mp4',
  '.ico': 'image/x-icon'
};

const server = http.createServer((req, res) => {
  let urlPath = req.url.split('?')[0];

  // ---- ROTAS DA API ----
  if (urlPath.startsWith('/api/')) {
    const apiPath = path.join(__dirname, urlPath + '.js');
    
    if (fs.existsSync(apiPath)) {
      delete require.cache[require.resolve(apiPath)];
      const handler = require(apiPath);

      let body = '';
      req.on('data', chunk => body += chunk);
      req.on('end', () => {
        try { req.body = body ? JSON.parse(body) : {}; } catch { req.body = {}; }
        handler(req, res);
      });
      return;
    } else {
      res.writeHead(404, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ error: 'Rota API não encontrada' }));
    }
  }

  // ---- ARQUIVOS ESTÁTICOS ----
  if (urlPath === '/') urlPath = '/index.html';
  
  const filePath = path.join(__dirname, 'public', urlPath);

  if (fs.existsSync(filePath) && fs.statSync(filePath).isFile()) {
    const ext = path.extname(filePath);
    res.writeHead(200, { 'Content-Type': mimeTypes[ext] || 'application/octet-stream' });
    fs.createReadStream(filePath).pipe(res);
  } else {
    res.writeHead(404, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end('<h1>404 - Página não encontrada</h1>');
  }
});

// O '0.0.0.0' permite acesso de outros celulares na mesma rede Wi-Fi
const PORT = process.env.PORT || 3000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`\n🚀 Servidor rodando!`);
  console.log(`👉 Local: http://localhost:${PORT}`);
  console.log(`👉 Rede:  http://192.168.100.35:${PORT}\n`);
});
