// Dev-only static server for the dev/ folder (QR scan test page).
const http = require("http"), fs = require("fs"), path = require("path");
const root = __dirname;
http.createServer((req, res) => {
  const file = path.join(root, path.normalize(decodeURIComponent(req.url.split("?")[0])).replace(/^([\/])+/, ""));
  if (!file.startsWith(root)) { res.writeHead(403); return res.end(); }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); return res.end("not found"); }
    res.writeHead(200, { "Content-Type": file.endsWith(".html") ? "text/html" : "image/png" });
    res.end(data);
  });
}).listen(8765, "127.0.0.1");
