// API配置文件
export const API_CONFIG = {
  // 智谱AI API配置
  ZHIPU: {
    BASE_URL: 'https://open.bigmodel.cn/api/paas/v4',
    FILES_ENDPOINT: '/files',
    VOICE_CLONE_ENDPOINT: '/voice/clone',
    // 从环境变量获取API Token
    TOKEN: import.meta.env.VITE_ZHIPU_API_TOKEN || '',
  },

  // 检查是否已配置有效的token
  isConfigured(): boolean {
    const token = this.ZHIPU.TOKEN
    return Boolean(token && token !== 'your_api_token_here' && token !== 'your_production_api_token_here' && token.length > 0)
  },

  // 获取完整的上传URL
  getUploadUrl(): string {
    return this.ZHIPU.BASE_URL + this.ZHIPU.FILES_ENDPOINT
  },

  // 获取语音克隆URL
  getVoiceCloneUrl(): string {
    return this.ZHIPU.BASE_URL + this.ZHIPU.VOICE_CLONE_ENDPOINT
  },

  // 获取授权头
  getAuthHeader(): string {
    return `Bearer ${this.ZHIPU.TOKEN}`
  },

  // 生成唯一请求ID
  generateRequestId(): string {
    return `voice_clone_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`
  },

  // 配置检查和提示
  getConfigStatus(): {
    isConfigured: boolean
    message: string
    type: 'success' | 'warning' | 'error'
  } {
    const token = this.ZHIPU.TOKEN
    if (!token) {
      return {
        isConfigured: false,
        message: 'API Token未配置',
        type: 'error'
      }
    }
    if (token === 'your_api_token_here' || token === 'your_production_api_token_here') {
      return {
        isConfigured: false,
        message: '请配置您的智谱AI API Token',
        type: 'warning'
      }
    }
    return {
      isConfigured: true,
      message: 'API Token配置正确',
      type: 'success'
    }
  }
}