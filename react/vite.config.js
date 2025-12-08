import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': {
        // 1. 'nginx' adalah nama service di docker-compose.yml
        // 2. Port '80' adalah port internal Nginx (sebelum dimapping ke 8082 di laptop kt)
        target: 'http://nginx:80', 
        changeOrigin: true,
        secure: false,
      },
      '/socket.io': {
        target: 'http://nodejs:3001',
        ws: true,
      }
    }
  }
})