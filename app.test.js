const http = require('http');

const targetUrl = process.env.APP_URL || 'http://localhost:3000';
const healthUrl = new URL('/health', targetUrl).toString();

const test = () => {
  http.get(healthUrl, (res) => {
    if (res.statusCode === 200) {
      console.log('✓ Health check passed');
      process.exit(0);
    } else {
      console.error('✗ Health check failed');
      process.exit(1);
    }
  }).on('error', (err) => {
    console.error('✗ Test failed:', err.message);
    process.exit(1);
  });
};
setTimeout(test, 1000);
