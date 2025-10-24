import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'

export default defineConfig(({ mode }) => {
  const isProduction = mode === 'production'

  return {
    plugins: [vue()],
    resolve: {
      alias: {
        '@': resolve(__dirname, 'src')
      }
    },
    base: isProduction ? '/' : '/',
    build: {
      outDir: 'dist',
      assetsDir: 'assets',
      sourcemap: !isProduction,
      minify: isProduction,
      rollupOptions: {
        output: {
          manualChunks: {
            vendor: ['vue'],
            api: ['./src/config/api.ts']
          }
        }
      },
      chunkSizeWarningLimit: 1000
    },
    server: {
      host: true,
      port: 5173,
      cors: true
    },
    preview: {
      host: true,
      port: 4173,
      cors: true
    }
  }
})