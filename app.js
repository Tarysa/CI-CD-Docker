const http = require('http');
const server = http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, {'Content-Type': 'application/json'});
    res.end(JSON.stringify({status: 'healthy', version: process.env.VERSION || '1.0'}));
  } else {
    res.writeHead(200);
    res.end('Hello CI/CD!');
  }
});
server.listen(3000, () => console.log('Server ready on port 3000'));
console.log("updated");
