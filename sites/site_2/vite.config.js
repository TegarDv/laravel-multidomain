import { defineConfig } from 'vite';
import laravel from 'laravel-vite-plugin';
import tailwindcss from '@tailwindcss/vite';
import path from 'path';

// Root project directory (two levels up from sites/site_x)
const rootDir = path.resolve(__dirname, '../../');

export default defineConfig({
    plugins: [
        laravel({
            input: ['resources/css/app.css', 'resources/js/app.js'],
            refresh: true,
        }),
        tailwindcss(),
    ],
    resolve: {
        // Ensure Vite resolves packages from root node_modules
        modules: [path.resolve(rootDir, 'node_modules'), 'node_modules'],
    },
    server: {
        watch: {
            ignored: ['**/storage/framework/views/**'],
        },
    },
});
