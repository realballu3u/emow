<template>
  <div class="glass-effect rounded-3xl p-8 text-white">
    <div class="text-center mb-6">
      <div class="text-6xl mb-4 animate-pulse">🎤✨</div>
      <h2 class="text-2xl font-bold mb-2">语音克隆工作室</h2>
      <p class="opacity-80">复制您的声音，生成个性化语音内容</p>
    </div>

    <!-- API配置警告 -->
    <div v-if="!isApiConfigured" class="mb-6 p-4 bg-yellow-500/20 rounded-lg text-yellow-200 text-sm">
      <p class="text-center">
        ⚠️ 智谱AI API Token未配置，无法使用语音克隆功能
      </p>
      <p class="text-xs text-center opacity-80 mt-1">
        请在 src/config/api.ts 中设置您的API Token
      </p>
    </div>

    <!-- 选择要克隆的声音 -->
    <div class="space-y-4">
      <div>
        <label class="block text-sm font-medium mb-2">选择要克隆的声音</label>
        <select
          v-model="selectedVoiceId"
          :disabled="!isApiConfigured || isCloning"
          class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50 disabled:opacity-50"
        >
          <option value="" disabled>请选择一个已上传的声音</option>
          <option
            v-for="voice in displayUploadedVoices"
            :key="voice.id"
            :value="voice.id"
          >
            {{ voice.name }}
          </option>
        </select>
      </div>

      <!-- 输入要生成的文本 -->
      <div>
        <label class="block text-sm font-medium mb-2">要生成的文本内容</label>
        <textarea
          v-model="cloneText"
          :disabled="!isApiConfigured || isCloning"
          placeholder="输入您想要用克隆声音朗读的内容，比如：宝贝，今天要乖乖吃饭哦~"
          rows="3"
          class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 placeholder-white/60 text-white focus:outline-none focus:ring-2 focus:ring-white/50 disabled:opacity-50 resize-none"
        ></textarea>
      </div>

      <!-- 克隆参数设置 -->
      <div class="grid grid-cols-2 gap-4">
        <div>
          <label class="block text-sm font-medium mb-2">音色名称</label>
          <input
            v-model="voiceName"
            :disabled="!isApiConfigured || isCloning"
            type="text"
            placeholder="自定义音色名称"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 placeholder-white/60 text-white focus:outline-none focus:ring-2 focus:ring-white/50 disabled:opacity-50"
          />
        </div>
        <div>
          <label class="block text-sm font-medium mb-2">示例文本（可选）</label>
          <input
            v-model="sampleText"
            :disabled="!isApiConfigured || isCloning"
            type="text"
            placeholder="原始音频的文本内容"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 placeholder-white/60 text-white focus:outline-none focus:ring-2 focus:ring-white/50 disabled:opacity-50"
          />
        </div>
      </div>

      <!-- 克隆按钮 -->
      <button
        @click="startVoiceCloning"
        :disabled="!canClone || !isApiConfigured || isCloning"
        class="w-full py-3 px-6 bg-gradient-to-r from-cute-purple to-cute-blue text-white rounded-xl font-medium hover:shadow-lg transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
      >
        <span v-if="isCloning" class="flex items-center justify-center">
          <div class="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin mr-2"></div>
          克隆中... {{ cloneProgress }}%
        </span>
        <span v-else class="flex items-center justify-center">
          <span class="mr-2">🎭</span>
          开始语音克隆
        </span>
      </button>

      <!-- 克隆进度条 -->
      <div v-if="isCloning" class="mt-4">
        <div class="flex items-center justify-between text-sm mb-2">
          <span>正在克隆语音...</span>
          <span>{{ cloneProgress }}%</span>
        </div>
        <div class="h-2 bg-white/20 rounded-full overflow-hidden">
          <div
            class="h-full bg-gradient-to-r from-cute-purple to-cute-blue transition-all duration-300"
            :style="{ width: `${cloneProgress}%` }"
          ></div>
        </div>
      </div>

      <!-- 克隆状态提示 -->
      <div v-if="cloneStatus === 'success'" class="mt-4 p-4 bg-green-500/20 rounded-lg text-green-200">
        <div class="flex items-center mb-2">
          <span class="text-xl mr-2">✅</span>
          <span class="font-medium">语音克隆成功！</span>
        </div>
        <p class="text-sm opacity-80 mb-3">您可以试听克隆的语音或保存到本地</p>
        <div class="flex space-x-3">
          <button
            @click="playClonedVoice"
            :disabled="isPlayingCloned"
            class="flex-1 py-2 px-4 bg-green-500/30 hover:bg-green-500/40 rounded-lg transition-colors disabled:opacity-50"
          >
            {{ isPlayingCloned ? '播放中...' : '🔊 试听' }}
          </button>
          <button
            @click="saveClonedVoice"
            class="flex-1 py-2 px-4 bg-blue-500/30 hover:bg-blue-500/40 rounded-lg transition-colors"
          >
            💾 保存到音色包
          </button>
        </div>
      </div>

      <div v-if="cloneStatus === 'error' && cloneError" class="mt-4 p-4 bg-red-500/20 rounded-lg text-red-200">
        <div class="flex items-center mb-2">
          <span class="text-xl mr-2">❌</span>
          <span class="font-medium">语音克隆失败</span>
        </div>
        <p class="text-sm opacity-80">{{ cloneError }}</p>
      </div>
    </div>

    <!-- 克隆历史记录 -->
    <div v-if="displayClonedVoices.length > 0" class="mt-8 pt-6 border-t border-white/20">
      <h3 class="text-lg font-medium mb-4">克隆历史</h3>
      <div class="space-y-3">
        <div
          v-for="cloned in displayClonedVoices"
          :key="cloned.id"
          class="bg-white/10 rounded-xl p-4 hover:bg-white/20 transition-all duration-300"
        >
          <div class="flex items-center justify-between mb-2">
            <div>
              <h4 class="font-medium">{{ cloned.name }}</h4>
              <p class="text-sm opacity-60">{{ cloned.originalText }}</p>
            </div>
            <div class="flex space-x-2">
              <button
                @click="playClonedHistory(cloned)"
                :disabled="isPlaying === cloned.id"
                class="p-2 bg-cute-purple/20 hover:bg-cute-purple/30 rounded-lg transition-colors"
              >
                <span v-if="isPlaying !== cloned.id" class="text-sm">▶️</span>
                <span v-else class="text-sm animate-pulse">⏸️</span>
              </button>
              <button
                @click="deleteClonedHistory(cloned.id)"
                class="p-2 bg-red-500/20 hover:bg-red-500/30 rounded-lg transition-colors"
              >
                <span class="text-sm">🗑️</span>
              </button>
            </div>
          </div>
          <audio
            :ref="`audio-cloned-${cloned.id}`"
            :src="cloned.audioUrl"
            @ended="() => isPlaying = null"
            class="hidden"
          />
        </div>
      </div>
    </div>

    <!-- 使用提示 -->
    <div class="mt-6 p-4 bg-white/10 rounded-xl">
      <h4 class="font-medium mb-2 text-center">🎯 使用提示</h4>
      <ul class="text-sm opacity-80 space-y-1">
        <li>• 选择已上传到智谱AI的声音文件进行克隆</li>
        <li>• 输入您想要生成的文本内容</li>
        <li>• 克隆完成后可以试听和保存</li>
        <li>• 保存的克隆语音会出现在音色包中</li>
      </ul>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { API_CONFIG } from '../config/api'

interface UploadedVoice {
  id: string
  name: string
  fileId: string // 智谱AI返回的文件ID
  timestamp: number
}

interface ClonedVoice {
  id: string
  name: string
  originalText: string
  audioUrl: string
  audioBlob?: Blob
  timestamp: number
  fileId?: string
}

const props = defineProps<{
  uploadedVoices?: UploadedVoice[]
  clonedVoices?: ClonedVoice[]
}>()

const emit = defineEmits<{
  clonedVoiceSaved: [clonedVoice: ClonedVoice]
}>()

// 状态管理
const selectedVoiceId = ref('')
const cloneText = ref('')
const voiceName = ref('')
const sampleText = ref('')
const isCloning = ref(false)
const cloneProgress = ref(0)
const cloneStatus = ref<'idle' | 'cloning' | 'success' | 'error'>('idle')
const cloneError = ref('')
const currentClonedAudio = ref<string>('')
const isPlayingCloned = ref(false)

// 历史记录
const localClonedVoices = ref<ClonedVoice[]>([])
const isPlaying = ref<string | null>(null)

// 检查API配置状态
const isApiConfigured = API_CONFIG.isConfigured()

// 计算属性：使用传入的数据或本地数据
const displayUploadedVoices = computed(() => {
  return props.uploadedVoices || []
})

const displayClonedVoices = computed(() => {
  return [...(props.clonedVoices || []), ...localClonedVoices.value]
})

// 检查是否可以开始克隆
const canClone = computed(() => {
  return selectedVoiceId.value.trim() && cloneText.value.trim() && voiceName.value.trim()
})

// 语音克隆函数
const startVoiceCloning = async () => {
  if (!canClone.value || !isApiConfigured) return

  isCloning.value = true
  cloneStatus.value = 'cloning'
  cloneProgress.value = 0
  cloneError.value = ''

  try {
    const selectedVoice = displayUploadedVoices.value.find(v => v.id === selectedVoiceId.value)
    if (!selectedVoice) {
      throw new Error('未选择有效的声音文件')
    }

    const requestData = {
      model: 'cogtts-clone',
      voice_name: voiceName.value.trim(),
      text: sampleText.value.trim() || undefined,
      input: cloneText.value.trim(),
      file_id: selectedVoice.fileId,
      request_id: API_CONFIG.generateRequestId()
    }

    console.log('发送语音克隆请求:', requestData)

    // 模拟API调用进度
    const progressInterval = setInterval(() => {
      if (cloneProgress.value < 90) {
        cloneProgress.value += Math.random() * 20
        if (cloneProgress.value > 90) cloneProgress.value = 90
      }
    }, 500)

    // 发送API请求
    const response = await fetch(API_CONFIG.getVoiceCloneUrl(), {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': API_CONFIG.getAuthHeader()
      },
      body: JSON.stringify(requestData)
    })

    clearInterval(progressInterval)
    cloneProgress.value = 95

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}))
      throw new Error(errorData.message || `HTTP ${response.status}: ${response.statusText}`)
    }

    const result = await response.json()
    console.log('语音克隆成功:', result)

    cloneProgress.value = 100
    cloneStatus.value = 'success'

    // 处理返回的音频数据
    if (result.audio_url || result.data?.audio_url) {
      currentClonedAudio.value = result.audio_url || result.data.audio_url

      // 下载音频数据
      const audioResponse = await fetch(currentClonedAudio.value)
      const audioBlob = await audioResponse.blob()

      // 创建本地URL
      const localAudioUrl = URL.createObjectURL(audioBlob)
      currentClonedAudio.value = localAudioUrl
    }

  } catch (error) {
    console.error('语音克隆失败:', error)
    cloneStatus.value = 'error'
    cloneError.value = error instanceof Error ? error.message : '克隆失败，请重试'
  } finally {
    isCloning.value = false
    if (cloneStatus.value !== 'success') {
      setTimeout(() => {
        cloneProgress.value = 0
        cloneStatus.value = 'idle'
      }, 3000)
    }
  }
}

// 播放克隆的语音
const playClonedVoice = () => {
  if (!currentClonedAudio.value) return

  const audio = new Audio(currentClonedAudio.value)
  audio.onplay = () => isPlayingCloned.value = true
  audio.onended = () => isPlayingCloned.value = false
  audio.onerror = () => isPlayingCloned.value = false

  audio.play().catch(error => {
    console.error('播放失败:', error)
    isPlayingCloned.value = false
  })
}

// 保存克隆的语音
const saveClonedVoice = () => {
  if (!currentClonedAudio.value) return

  const clonedVoice: ClonedVoice = {
    id: Date.now().toString(),
    name: voiceName.value.trim(),
    originalText: cloneText.value.trim(),
    audioUrl: currentClonedAudio.value,
    timestamp: Date.now()
  }

  localClonedVoices.value.push(clonedVoice)
  emit('clonedVoiceSaved', clonedVoice)

  // 重置表单
  resetForm()
}

// 播放历史克隆语音
const playClonedHistory = (cloned: ClonedVoice) => {
  const audioElement = document.querySelector(`audio[ref="audio-cloned-${cloned.id}"]`) as HTMLAudioElement

  if (!audioElement) return

  if (isPlaying.value === cloned.id) {
    audioElement.pause()
    isPlaying.value = null
    return
  }

  // 停止其他播放
  document.querySelectorAll('audio').forEach(audio => audio.pause())

  audioElement.play()
  isPlaying.value = cloned.id
}

// 删除历史记录
const deleteClonedHistory = (clonedId: string) => {
  // 先从本地数据中查找和删除
  const index = localClonedVoices.value.findIndex(c => c.id === clonedId)
  if (index > -1) {
    const cloned = localClonedVoices.value[index]
    if (cloned.audioUrl.startsWith('blob:')) {
      URL.revokeObjectURL(cloned.audioUrl)
    }
    localClonedVoices.value.splice(index, 1)
  }
}

// 重置表单
const resetForm = () => {
  selectedVoiceId.value = ''
  cloneText.value = ''
  voiceName.value = ''
  sampleText.value = ''
  cloneProgress.value = 0
  cloneStatus.value = 'idle'
  cloneError.value = ''
  currentClonedAudio.value = ''
}
</script>