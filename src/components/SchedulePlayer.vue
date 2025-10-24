<template>
  <div class="glass-effect rounded-3xl p-8 text-white">
    <div class="text-center mb-6">
      <div class="text-6xl mb-4 animate-pulse-slow">⏰</div>
      <h2 class="text-2xl font-bold mb-2">定时播放</h2>
      <p class="opacity-80">设置定时任务，自动播放声音给爱宠听</p>
    </div>

    <div class="grid md:grid-cols-2 gap-8">
      <!-- 设置定时任务 -->
      <div class="space-y-4">
        <h3 class="text-lg font-medium mb-3">创建定时任务</h3>

        <div>
          <label class="block text-sm font-medium mb-2">选择声音类型</label>
          <div class="grid grid-cols-3 gap-2 mb-3">
            <button
              @click="scheduleForm.voiceType = 'recorded'"
              :class="[
                'py-2 px-3 rounded-lg text-sm font-medium transition-all duration-300',
                scheduleForm.voiceType === 'recorded'
                  ? 'bg-white text-purple-600'
                  : 'bg-white/20 text-white/80 hover:bg-white/30'
              ]"
            >
              🎤 录制
            </button>
            <button
              @click="scheduleForm.voiceType = 'voicepack'"
              :class="[
                'py-2 px-3 rounded-lg text-sm font-medium transition-all duration-300',
                scheduleForm.voiceType === 'voicepack'
                  ? 'bg-white text-purple-600'
                  : 'bg-white/20 text-white/80 hover:bg-white/30'
              ]"
            >
              🎭 音色包
            </button>
            <button
              @click="scheduleForm.voiceType = 'cloned'"
              :class="[
                'py-2 px-3 rounded-lg text-sm font-medium transition-all duration-300',
                scheduleForm.voiceType === 'cloned'
                  ? 'bg-white text-purple-600'
                  : 'bg-white/20 text-white/80 hover:bg-white/30'
              ]"
            >
              ✨ 克隆
            </button>
          </div>
        </div>

        <div>
          <label class="block text-sm font-medium mb-2">
            选择{{ getVoiceTypeLabel(scheduleForm.voiceType) }}
          </label>
          <select
            v-model="scheduleForm.voiceId"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
          >
            <option value="" disabled>请选择一个{{ getVoiceTypeLabel(scheduleForm.voiceType) }}</option>
            <option
              v-for="voice in getVoicesByType(scheduleForm.voiceType)"
              :key="voice.id"
              :value="voice.id"
            >
              {{ getVoiceDisplayText(voice, scheduleForm.voiceType) }}
            </option>
          </select>
        </div>

        <div>
          <label class="block text-sm font-medium mb-2">播放时间</label>
          <input
            v-model="scheduleForm.time"
            type="time"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
          />
        </div>

        <div>
          <label class="block text-sm font-medium mb-2">重复频率</label>
          <select
            v-model="scheduleForm.repeat"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
          >
            <option value="once">仅一次</option>
            <option value="daily">每天</option>
            <option value="weekly">每周</option>
            <option value="custom">自定义</option>
          </select>
        </div>

        <div v-if="scheduleForm.repeat === 'custom'">
          <label class="block text-sm font-medium mb-2">自定义间隔（小时）</label>
          <input
            v-model.number="scheduleForm.customInterval"
            type="number"
            min="1"
            max="24"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
          />
        </div>

        <button
          @click="addSchedule"
          :disabled="!canAddSchedule"
          class="w-full py-3 px-6 bg-gradient-to-r from-cute-yellow to-cute-pink text-purple-800 rounded-xl font-medium hover:shadow-lg transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          📅 添加定时任务
        </button>
      </div>

      <!-- 定时任务列表 -->
      <div>
        <h3 class="text-lg font-medium mb-3">活跃的定时任务</h3>

        <div v-if="schedules.length === 0" class="text-center py-8">
          <div class="text-3xl mb-2 opacity-60">📅</div>
          <p class="opacity-80">还没有设置定时任务</p>
        </div>

        <div v-else class="space-y-3">
          <div
            v-for="schedule in schedules"
            :key="schedule.id"
            class="bg-white/10 rounded-xl p-4"
          >
            <div class="flex items-center justify-between mb-2">
              <h4 class="font-medium">{{ getVoiceName(schedule.voiceId) }}</h4>
              <div class="flex items-center space-x-2">
                <span
                  :class="[
                    'px-2 py-1 rounded-full text-xs',
                    schedule.isActive
                      ? 'bg-green-500/30 text-green-200'
                      : 'bg-gray-500/30 text-gray-200'
                  ]"
                >
                  {{ schedule.isActive ? '活跃' : '已暂停' }}
                </span>
                <button
                  @click="toggleSchedule(schedule.id)"
                  class="p-2 hover:bg-white/10 rounded-lg transition-colors"
                >
                  <span v-if="schedule.isActive" class="text-sm">✅</span>
                  <span v-else class="text-sm">⏸️</span>
                </button>
                <button
                  @click="deleteSchedule(schedule.id)"
                  class="p-2 hover:bg-red-500/30 rounded-lg transition-colors"
                >
                  <span class="text-sm">❌</span>
                </button>
              </div>
            </div>

            <div class="text-sm opacity-80">
              <p>🕐 {{ schedule.time }}</p>
              <p>🔄 {{ getRepeatText(schedule.repeat, schedule.customInterval) }}</p>
              <p v-if="schedule.nextPlay">
                ⏰ 下次播放: {{ formatDateTime(schedule.nextPlay) }}
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 文字转语音功能 -->
    <div class="mt-8 pt-8 border-t border-white/20">
      <h3 class="text-lg font-medium mb-4 text-center">💬 AI语音合成</h3>

      <!-- API配置警告 -->
      <div v-if="!isApiConfigured" class="mb-6 p-4 bg-yellow-500/20 rounded-lg text-yellow-200 text-sm">
        <p class="text-center">
          ⚠️ 智谱AI API Token未配置，只能使用浏览器默认语音
        </p>
        <p class="text-xs text-center opacity-80 mt-1">
          配置API Token后可使用AI语音克隆功能
        </p>
      </div>

      <div class="max-w-2xl mx-auto space-y-4">
        <!-- 语音类型选择 -->
        <div class="grid grid-cols-2 gap-4">
          <button
            @click="ttsMode = 'browser'"
            :class="[
              'py-2 px-4 rounded-lg text-sm font-medium transition-all duration-300',
              ttsMode === 'browser'
                ? 'bg-white text-purple-600'
                : 'bg-white/20 text-white/80 hover:bg-white/30'
            ]"
          >
            🌐 浏览器语音
          </button>
          <button
            @click="ttsMode = 'ai'"
            :disabled="!isApiConfigured"
            :class="[
              'py-2 px-4 rounded-lg text-sm font-medium transition-all duration-300',
              ttsMode === 'ai'
                ? 'bg-white text-purple-600'
                : 'bg-white/20 text-white/80 hover:bg-white/30 disabled:opacity-50 disabled:cursor-not-allowed'
            ]"
          >
            🤖 AI语音克隆
          </button>
        </div>

        <!-- AI语音克隆选项 -->
        <div v-if="ttsMode === 'ai'" class="space-y-4">
          <div>
            <label class="block text-sm font-medium mb-2">选择声音模板</label>
            <select
              v-model="selectedVoiceForTTS"
              class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
            >
              <option value="" disabled>请选择一个已上传的声音</option>
              <option
                v-for="voice in displayUploadedVoices"
                :key="voice.id"
                :value="voice.id"
              >
                🎤 {{ voice.name }}
              </option>
            </select>
          </div>

          <div>
            <label class="block text-sm font-medium mb-2">音色名称（可选）</label>
            <input
              v-model="ttsVoiceName"
              type="text"
              placeholder="自定义AI音色名称"
              class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 placeholder-white/60 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
            />
          </div>
        </div>

        <!-- 浏览器语音选项 -->
        <div v-if="ttsMode === 'browser'">
          <select
            v-model="ttsVoice"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
          >
            <option value="">默认声音</option>
            <option v-for="voice in availableVoices" :key="voice.name" :value="voice.name">
              {{ voice.name }} ({{ voice.lang }})
            </option>
          </select>
        </div>

        <!-- 文本输入 -->
        <div>
          <label class="block text-sm font-medium mb-2">要转换的文本</label>
          <textarea
            v-model="ttsText"
            placeholder="输入想要对爱宠说的话，比如：宝贝，要乖乖吃饭哦，妈妈很快就回来了~"
            rows="3"
            class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 placeholder-white/60 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
          ></textarea>
        </div>

        <!-- 操作按钮 -->
        <div class="flex space-x-4">
          <button
            @click="generateTTS"
            :disabled="!ttsText.trim() || isGeneratingTTS || (ttsMode === 'ai' && !selectedVoiceForTTS)"
            class="flex-1 px-6 py-3 bg-gradient-to-r from-cute-blue to-cute-purple text-white rounded-xl font-medium hover:shadow-lg transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            <span v-if="isGeneratingTTS" class="flex items-center justify-center">
              <div class="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin mr-2"></div>
              生成中... {{ ttsProgress }}%
            </span>
            <span v-else>
              {{ ttsMode === 'ai' ? '🤖 生成AI语音' : '🔊 播放语音' }}
            </span>
          </button>

          <button
            v-if="generatedTTSAudio"
            @click="downloadTTS"
            class="px-6 py-3 bg-gradient-to-r from-cute-green to-cute-blue text-white rounded-xl font-medium hover:shadow-lg transition-all duration-300"
          >
            📥 下载
          </button>
        </div>

        <!-- 生成进度条 -->
        <div v-if="isGeneratingTTS" class="mt-4">
          <div class="flex items-center justify-between text-sm mb-2">
            <span>{{ ttsMode === 'ai' ? '正在生成AI语音...' : '正在处理...' }}</span>
            <span>{{ ttsProgress }}%</span>
          </div>
          <div class="h-2 bg-white/20 rounded-full overflow-hidden">
            <div
              class="h-full bg-gradient-to-r from-cute-blue to-cute-purple transition-all duration-300"
              :style="{ width: `${ttsProgress}%` }"
            ></div>
          </div>
        </div>

        <!-- 生成状态提示 -->
        <div v-if="ttsStatus === 'success'" class="mt-4 p-4 bg-green-500/20 rounded-lg text-green-200">
          <div class="flex items-center mb-2">
            <span class="text-xl mr-2">✅</span>
            <span class="font-medium">语音生成成功！</span>
          </div>
          <div class="flex space-x-3">
            <button
              @click="playGeneratedTTS"
              :disabled="isPlayingGenerated"
              class="flex-1 py-2 px-4 bg-green-500/30 hover:bg-green-500/40 rounded-lg transition-colors disabled:opacity-50"
            >
              {{ isPlayingGenerated ? '播放中...' : '🔊 试听' }}
            </button>
            <button
              @click="saveTTSVoice"
              class="flex-1 py-2 px-4 bg-blue-500/30 hover:bg-blue-500/40 rounded-lg transition-colors"
            >
              💾 保存到音色包
            </button>
          </div>
        </div>

        <div v-if="ttsStatus === 'error' && ttsError" class="mt-4 p-4 bg-red-500/20 rounded-lg text-red-200">
          <div class="flex items-center mb-2">
            <span class="text-xl mr-2">❌</span>
            <span class="font-medium">生成失败</span>
          </div>
          <p class="text-sm opacity-80">{{ ttsError }}</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { API_CONFIG } from '../config/api'

interface SavedVoice {
  id: string
  name: string
  blob: Blob
  timestamp: number
  fileId?: string // 智谱AI返回的文件ID
}

interface Schedule {
  id: string
  voiceId: string
  time: string
  repeat: 'once' | 'daily' | 'weekly' | 'custom'
  customInterval?: number
  isActive: boolean
  nextPlay?: number
  isVoicePack?: boolean
  isClonedVoice?: boolean
}

interface VoicePack {
  id: string
  name: string
  description: string
  icon: string
  category: string
  size: number
  duration: string
  rating: number
  isPremium: boolean
  audioBlob?: Blob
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
  savedVoices: SavedVoice[]
  uploadedVoices?: SavedVoice[]
  installedPacks?: VoicePack[]
  clonedVoices?: ClonedVoice[]
}>()

const schedules = ref<Schedule[]>([])
const availableVoices = ref<SpeechSynthesisVoice[]>([])
const displayUploadedVoices = computed(() => {
  return props.uploadedVoices || []
})

// TTS状态管理
const ttsText = ref('')
const ttsVoice = ref('')
const isPlayingTTS = ref(false)

// AI语音克隆状态管理
const ttsMode = ref<'browser' | 'ai'>('browser')
const selectedVoiceForTTS = ref('')
const ttsVoiceName = ref('')
const isGeneratingTTS = ref(false)
const ttsProgress = ref(0)
const ttsStatus = ref<'idle' | 'generating' | 'success' | 'error'>('idle')
const ttsError = ref('')
const generatedTTSAudio = ref<string>('')
const isPlayingGenerated = ref(false)

// 检查API配置状态
const isApiConfigured = API_CONFIG.isConfigured()

const scheduleForm = ref({
  voiceId: '',
  time: '',
  repeat: 'once' as 'once' | 'daily' | 'weekly' | 'custom',
  customInterval: 2,
  voiceType: 'recorded' as 'recorded' | 'voicepack' | 'cloned'
})

const canAddSchedule = computed(() => {
  return scheduleForm.value.voiceId &&
         scheduleForm.value.time &&
         (scheduleForm.value.repeat !== 'custom' || scheduleForm.value.customInterval > 0)
})

const getVoiceName = (voiceId: string): string => {
  const voice = props.savedVoices.find(v => v.id === voiceId)
  const pack = props.installedPacks?.find(p => p.id === voiceId)
  return voice?.name || pack?.name || '未知声音'
}

const getVoiceTypeLabel = (voiceType: string): string => {
  switch (voiceType) {
    case 'recorded': return '录制的声音'
    case 'voicepack': return '音色包'
    case 'cloned': return '克隆语音'
    default: return '声音'
  }
}

const getVoicesByType = (voiceType: string) => {
  switch (voiceType) {
    case 'recorded': return props.savedVoices
    case 'voicepack': return props.installedPacks || []
    case 'cloned': return props.clonedVoices || []
    default: return props.savedVoices
  }
}

const getVoiceDisplayText = (voice: any, voiceType: string): string => {
  switch (voiceType) {
    case 'voicepack': return (voice.icon || '🎭') + ' ' + voice.name
    case 'cloned': return '✨ ' + voice.name
    default: return voice.name
  }
}

const getRepeatText = (repeat: string, customInterval?: number): string => {
  switch (repeat) {
    case 'once': return '仅一次'
    case 'daily': return '每天'
    case 'weekly': return '每周'
    case 'custom': return `每${customInterval}小时`
    default: return repeat
  }
}

const formatDateTime = (timestamp: number): string => {
  return new Date(timestamp).toLocaleString('zh-CN')
}

const addSchedule = () => {
  if (!canAddSchedule.value) return

  const schedule: Schedule = {
    id: Date.now().toString(),
    voiceId: scheduleForm.value.voiceId,
    time: scheduleForm.value.time,
    repeat: scheduleForm.value.repeat,
    customInterval: scheduleForm.value.customInterval,
    isVoicePack: scheduleForm.value.voiceType === 'voicepack',
    isClonedVoice: scheduleForm.value.voiceType === 'cloned',
    isActive: true,
    nextPlay: calculateNextPlay(scheduleForm.value.time, scheduleForm.value.repeat, scheduleForm.value.customInterval)
  }

  schedules.value.push(schedule)

  // 重置表单
  scheduleForm.value = {
    voiceId: '',
    time: '',
    repeat: 'once',
    customInterval: 2,
    voiceType: 'recorded'
  }
}

const calculateNextPlay = (time: string, repeat: string, customInterval?: number): number => {
  const now = new Date()
  const [hours, minutes] = time.split(':').map(Number)
  const nextPlay = new Date()
  nextPlay.setHours(hours, minutes, 0, 0)

  if (nextPlay <= now) {
    switch (repeat) {
      case 'once':
        nextPlay.setDate(nextPlay.getDate() + 1)
        break
      case 'daily':
        nextPlay.setDate(nextPlay.getDate() + 1)
        break
      case 'weekly':
        nextPlay.setDate(nextPlay.getDate() + 7)
        break
      case 'custom':
        nextPlay.setHours(nextPlay.getHours() + (customInterval || 2))
        break
    }
  }

  return nextPlay.getTime()
}

const toggleSchedule = (scheduleId: string) => {
  const schedule = schedules.value.find(s => s.id === scheduleId)
  if (schedule) {
    schedule.isActive = !schedule.isActive
  }
}

const deleteSchedule = (scheduleId: string) => {
  schedules.value = schedules.value.filter(s => s.id !== scheduleId)
}

// AI语音克隆生成函数
const generateAIVoice = async (text: string, voiceFileId: string, voiceName?: string): Promise<string> => {
  const requestData = {
    model: 'cogtts-clone',
    voice_name: voiceName || `voice_${Date.now()}`,
    text: undefined, // 可选参数
    input: text, // 必填参数
    file_id: voiceFileId, // 必填参数
    request_id: `tts_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`
  }

  console.log('发送AI语音克隆请求:', requestData)

  const response = await fetch('https://open.bigmodel.cn/api/paas/v4/voice/clone', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': API_CONFIG.getAuthHeader()
    },
    body: JSON.stringify(requestData)
  })

  if (!response.ok) {
    const errorData = await response.json().catch(() => ({}))
    throw new Error(errorData.message || `HTTP ${response.status}: ${response.statusText}`)
  }

  const result = await response.json()
  console.log('AI语音生成成功:', result)

  // 返回音频URL
  return result.audio_url || result.data?.audio_url
}

// 主要的TTS生成函数
const generateTTS = async () => {
  if (!ttsText.value.trim() || isGeneratingTTS.value) return

  if (ttsMode.value === 'browser') {
    // 浏览器语音播放
    playBrowserTTS()
  } else if (ttsMode.value === 'ai') {
    // AI语音生成
    if (!selectedVoiceForTTS.value) {
      ttsError.value = '请选择一个声音模板'
      ttsStatus.value = 'error'
      return
    }

    await generateAITTS()
  }
}

// 浏览器语音播放
const playBrowserTTS = () => {
  const utterance = new SpeechSynthesisUtterance(ttsText.value)

  if (ttsVoice.value) {
    const voice = availableVoices.value.find(v => v.name === ttsVoice.value)
    if (voice) {
      utterance.voice = voice
    }
  }

  utterance.lang = 'zh-CN'
  utterance.rate = 0.9
  utterance.pitch = 1.1

  utterance.onstart = () => {
    isPlayingTTS.value = true
  }

  utterance.onend = () => {
    isPlayingTTS.value = false
  }

  speechSynthesis.speak(utterance)
}

// AI语音生成
const generateAITTS = async () => {
  isGeneratingTTS.value = true
  ttsStatus.value = 'generating'
  ttsProgress.value = 0
  ttsError.value = ''

  try {
    const selectedVoice = displayUploadedVoices.value.find(v => v.id === selectedVoiceForTTS.value)
    if (!selectedVoice?.fileId) {
      throw new Error('未找到有效的声音文件ID')
    }

    // 模拟进度
    const progressInterval = setInterval(() => {
      if (ttsProgress.value < 90) {
        ttsProgress.value += Math.random() * 15
        if (ttsProgress.value > 90) ttsProgress.value = 90
      }
    }, 300)

    // 调用AI语音生成API
    const audioUrl = await generateAIVoice(
      ttsText.value.trim(),
      selectedVoice.fileId,
      ttsVoiceName.value.trim() || undefined
    )

    clearInterval(progressInterval)
    ttsProgress.value = 100

    // 获取音频数据
    const audioResponse = await fetch(audioUrl)
    const audioBlob = await audioResponse.blob()
    const localAudioUrl = URL.createObjectURL(audioBlob)

    generatedTTSAudio.value = localAudioUrl
    ttsStatus.value = 'success'

  } catch (error) {
    console.error('AI语音生成失败:', error)
    ttsStatus.value = 'error'
    ttsError.value = error instanceof Error ? error.message : '生成失败，请重试'
  } finally {
    isGeneratingTTS.value = false
    if (ttsStatus.value !== 'success') {
      setTimeout(() => {
        ttsProgress.value = 0
        ttsStatus.value = 'idle'
      }, 3000)
    }
  }
}

// 播放生成的AI语音
const playGeneratedTTS = () => {
  if (!generatedTTSAudio.value) return

  const audio = new Audio(generatedTTSAudio.value)
  audio.onplay = () => isPlayingGenerated.value = true
  audio.onended = () => isPlayingGenerated.value = false
  audio.onerror = () => isPlayingGenerated.value = false

  audio.play().catch(error => {
    console.error('播放失败:', error)
    isPlayingGenerated.value = false
  })
}

// 下载生成的语音
const downloadTTS = () => {
  if (!generatedTTSAudio.value) return

  const audio = new Audio(generatedTTSAudio.value)
  audio.addEventListener('loadedmetadata', () => {
    const a = document.createElement('a')
    a.href = generatedTTSAudio.value
    a.download = `${ttsVoiceName.value || 'AI语音'}_${Date.now()}.wav`
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
  })
}

// 保存到音色包
const saveTTSVoice = () => {
  if (!generatedTTSAudio.value) return

  // 这里需要触发父组件事件来保存到音色包
  // 可以通过emit通知父组件
  console.log('保存到音色包功能待实现')
}

// 检查并执行定时任务
const checkSchedules = () => {
  const now = Date.now()

  schedules.value.forEach(schedule => {
    if (schedule.isActive && schedule.nextPlay && now >= schedule.nextPlay) {
      // 播放声音、音色包或克隆语音
      if (schedule.isClonedVoice) {
        const cloned = props.clonedVoices?.find(c => c.id === schedule.voiceId)
        if (cloned?.audioUrl) {
          const audio = new Audio(cloned.audioUrl)
          audio.play()
        }
      } else if (schedule.isVoicePack) {
        const pack = props.installedPacks?.find(p => p.id === schedule.voiceId)
        if (pack?.audioBlob) {
          const audio = new Audio(URL.createObjectURL(pack.audioBlob))
          audio.play()
        }
      } else {
        const voice = props.savedVoices.find(v => v.id === schedule.voiceId)
        if (voice) {
          const audio = new Audio(URL.createObjectURL(voice.blob))
          audio.play()
        }
      }

      // 计算下次播放时间
      schedule.nextPlay = calculateNextPlay(
        schedule.time,
        schedule.repeat,
        schedule.customInterval
      )

      // 如果是一次性任务，完成后暂停
      if (schedule.repeat === 'once') {
        schedule.isActive = false
      }
    }
  })
}

let scheduleCheckInterval: number | null = null

onMounted(() => {
  // 获取可用的语音
  availableVoices.value = speechSynthesis.getVoices()

  // 监听语音列表变化
  speechSynthesis.onvoiceschanged = () => {
    availableVoices.value = speechSynthesis.getVoices()
  }

  // 每分钟检查一次定时任务
  scheduleCheckInterval = setInterval(checkSchedules, 60000)
})

onUnmounted(() => {
  if (scheduleCheckInterval) {
    clearInterval(scheduleCheckInterval)
  }
})
</script>