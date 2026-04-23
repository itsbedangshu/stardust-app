
const fs = require('fs');
const path = require('path');
const express = require('express');

const routesDir = '/Volumes/ssd/coc/sara/stardust_backend/backend/src/routes';
const files = fs.readdirSync(routesDir).filter(f => f.endsWith('.js') && !f.startsWith('._'));

console.log('--- Testing Route Files ---');
files.forEach(file => {
    try {
        const router = require(path.join(routesDir, file));
        if (typeof router !== 'function' && !(router.stack && router.stack.length)) {
             console.log(`❌ ${file}: Not a valid router/function`);
        } else {
             // Check if any layer has undefined handle
             const layers = router.stack || [];
             layers.forEach((layer, index) => {
                 if (layer.route) {
                     layer.route.stack.forEach((subLayer, subIndex) => {
                         if (typeof subLayer.handle !== 'function') {
                             console.log(`❌ ${file}: Route ${layer.route.path} has undefined handler at index ${subIndex}`);
                         }
                     });
                 } else if (typeof layer.handle !== 'function') {
                      console.log(`❌ ${file}: Middleware layer at index ${index} has undefined handler`);
                 }
             });
             console.log(`✅ ${file}: OK`);
        }
    } catch (err) {
        console.log(`💥 ${file}: CRASHED on require: ${err.message}`);
    }
});
