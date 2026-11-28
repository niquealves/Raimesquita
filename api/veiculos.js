const veiculos = [
  {
    id: 1,
    marca: 'Toyota',
    modelo: 'Corolla XEi',
    ano: 2022,
    km: 25000,
    preco: 145900,
    cambio: 'Automático',
    combustivel: 'Flex',
    tipo: 'Seminovo',
    imagem: 'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?auto=format&fit=crop&w=800&q=80'
  },
  {
    id: 2,
    marca: 'Honda',
    modelo: 'Civic Touring',
    ano: 2021,
    km: 38000,
    preco: 139900,
    cambio: 'Automático',
    combustivel: 'Gasolina',
    tipo: 'Seminovo',
    imagem: 'https://images.unsplash.com/photo-1590362891991-f776e747a588?auto=format&fit=crop&w=800&q=80'
  },
  {
    id: 3,
    marca: 'Jeep',
    modelo: 'Compass Limited',
    ano: 2023,
    km: 12000,
    preco: 189900,
    cambio: 'Automático',
    combustivel: 'Diesel',
    tipo: 'Seminovo',
    imagem: 'https://images.unsplash.com/photo-1606664515524-ed2f786a0bd6?auto=format&fit=crop&w=800&q=80'
  },
  {
    id: 4,
    marca: 'Volkswagen',
    modelo: 'T-Cross Highline',
    ano: 2022,
    km: 30000,
    preco: 129900,
    cambio: 'Automático',
    combustivel: 'Flex',
    tipo: 'Seminovo',
    imagem: 'https://images.unsplash.com/photo-1609521263047-f8f205293f24?auto=format&fit=crop&w=800&q=80'
  },
  {
    id: 5,
    marca: 'Hyundai',
    modelo: 'Creta Comfort',
    ano: 2023,
    km: 15000,
    preco: 138900,
    cambio: 'Automático',
    combustivel: 'Flex',
    tipo: 'Seminovo',
    imagem: 'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80'
  },
  {
    id: 6,
    marca: 'Chevrolet',
    modelo: 'Onix LTZ',
    ano: 2023,
    km: 18000,
    preco: 89900,
    cambio: 'Automático',
    combustivel: 'Flex',
    tipo: 'Seminovo',
    imagem: 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80'
  }
];

module.exports = (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Content-Type', 'application/json');

  if (req.method === 'OPTIONS') return res.status(200).end();
  if (req.method === 'GET') return res.status(200).json(veiculos);
  return res.status(405).json({ error: 'Método não permitido' });
};
