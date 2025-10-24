// 测试环境变量配置
import { API_CONFIG } from '../src/config/api.js'

console.log('🔍 测试环境变量配置:')
console.log('==================')

// 测试API Token配置
console.log('📡 API Token状态:', API_CONFIG.getConfigStatus())

// 测试API URL
console.log('🌐 上传URL:', API_CONFIG.getUploadUrl())
console.log('🎤 语音克隆URL:', API_CONFIG.getVoiceCloneUrl())

// 测试授权头
const authHeader = API_CONFIG.getAuthHeader()
console.log('🔐 授权头:', authHeader.substring(0, 20) + '...' + authHeader.substring(authHeader.length - 10))

// 测试请求ID生成
const requestId = API_CONFIG.generateRequestId()
console.log('🆔 请求ID示例:', requestId)

console.log('✅ 环境变量测试完成!')

if (API_CONFIG.isConfigured()) {
  console.log('🎉 API Token配置正确，可以正常使用智谱AI功能！')
} else {
  console.log('⚠️  API Token未配置或无效，请检查 .env.production 文件')
  console.log('💡 提示: 请确保在 .env.production 中设置了正确的 VITE_ZHIPU_API_TOKEN')
}