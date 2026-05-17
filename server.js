const http = require('http');
const https = require('https');

const TARGET_DOMAIN = process.env.TARGET_DOMAIN || 'example.com';
const TARGET_NAME = process.env.TARGET_NAME || 'default';
const PORT = process.env.LISTEN_PORT || 3456;

const log = (msg) => console.log(`[${TARGET_NAME}] ${new Date().toISOString()} - ${msg}`);

const server = http.createServer((req, res) => {
  const parsedUrl = require('url').parse(req.url, true);
  const queryString = parsedUrl.search || '';
  const targetPath = parsedUrl.pathname + queryString;
  const targetUrl = `https://${TARGET_DOMAIN}${targetPath}`;

  log(`Incoming: ${req.method} ${req.url} -> ${targetUrl}`);

  const headers = { ...req.headers };
  delete headers.host;

  const options = {
    hostname: TARGET_DOMAIN,
    port: 443,
    path: targetPath,
    method: req.method,
    headers: headers
  };

  const proxy = https.request(options, (proxyRes) => {
    log(`Response: ${proxyRes.statusCode}`);
    res.writeHead(proxyRes.statusCode, proxyRes.headers);
    proxyRes.pipe(res, { end: true });
  });

  req.pipe(proxy, { end: true });

  proxy.on('error', (err) => {
    log(`Proxy error: ${err.message}`);
    res.writeHead(502);
    res.end('Proxy error: ' + err.message);
  });
});

server.listen(PORT, () => log(`Proxy to ${TARGET_DOMAIN} on port ${PORT}`));