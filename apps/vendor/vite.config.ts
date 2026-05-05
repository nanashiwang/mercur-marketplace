import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'
import { mercurDashboardPlugin } from '@mercurjs/dashboard-sdk'

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const backendUrl =
    process.env.MEDUSA_BACKEND_URL ||
    env.MEDUSA_BACKEND_URL ||
    process.env.VITE_MEDUSA_BACKEND_URL ||
    env.VITE_MEDUSA_BACKEND_URL ||
    'http://localhost:9000'
  const vendorUrl =
    process.env.MERCUR_VENDOR_URL ||
    env.MERCUR_VENDOR_URL ||
    process.env.VITE_MERCUR_VENDOR_URL ||
    env.VITE_MERCUR_VENDOR_URL

  return {
    plugins: [
      react(),
      mercurDashboardPlugin({
        medusaConfigPath: '../../packages/api/medusa-config.ts',
        backendUrl,
        vendorUrl,
      }),
    ],
  }
})
