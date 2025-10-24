<template>
  <div class="glass-effect rounded-3xl p-8 text-white">
    <div class="text-center mb-6">
      <div class="text-6xl mb-4 animate-bounce-slow">🎀</div>
      <h2 class="text-2xl font-bold mb-2">音色下载中心</h2>
      <p class="opacity-80">下载有趣的音色和语音包，让陪伴更加丰富多彩</p>
    </div>

    <!-- 分类标签 -->
    <div class="flex flex-wrap justify-center gap-2 mb-6">
      <button
        v-for="category in categories"
        :key="category.id"
        @click="selectedCategory = category.id"
        :class="[
          'px-4 py-2 rounded-full text-sm font-medium transition-all duration-300',
          selectedCategory === category.id
            ? 'bg-gradient-to-r from-cute-pink to-cute-purple text-white'
            : 'bg-white/20 text-white/80 hover:bg-white/30'
        ]"
      >
        {{ category.name }}
      </button>
    </div>

    <!-- 音色包列表 -->
    <div class="space-y-4 max-h-96 overflow-y-auto pr-2">
      <div v-if="filteredVoicePacks.length === 0" class="text-center py-8">
        <div class="text-4xl mb-4 opacity-60">📦</div>
        <p class="opacity-80">该分类暂无音色包</p>
      </div>

      <div
        v-for="voicePack in filteredVoicePacks"
        :key="voicePack.id"
        class="bg-white/10 rounded-xl p-4 hover:bg-white/20 transition-all duration-300"
      >
        <div class="flex items-start justify-between">
          <div class="flex-1">
            <div class="flex items-center mb-2">
              <span class="text-2xl mr-2">{{ voicePack.icon }}</span>
              <h3 class="font-medium text-lg">{{ voicePack.name }}</h3>
              <span v-if="voicePack.isPremium" class="ml-2 px-2 py-1 bg-yellow-500/20 text-yellow-300 text-xs rounded-full">
                VIP
              </span>
            </div>
            <p class="text-sm opacity-80 mb-2">{{ voicePack.description }}</p>
            <div class="flex items-center text-xs opacity-60 space-x-4">
              <span>📁 {{ formatFileSize(voicePack.size) }}</span>
              <span>⏱️ {{ voicePack.duration }}</span>
              <span>⭐ {{ voicePack.rating }}</span>
            </div>
          </div>

          <div class="ml-4">
            <button
              @click="downloadVoicePack(voicePack)"
              :disabled="isDownloading(voicePack.id) || isInstalled(voicePack.id)"
              class="px-4 py-2 rounded-lg font-medium transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
              :class="[
                isInstalled(voicePack.id)
                  ? 'bg-green-500/20 text-green-300'
                  : 'bg-gradient-to-r from-cute-pink to-cute-purple text-white hover:shadow-lg'
              ]"
            >
              <span v-if="isDownloading(voicePack.id)" class="flex items-center">
                <div class="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin mr-2"></div>
                {{ getDownloadProgress(voicePack.id) }}%
              </span>
              <span v-else-if="isInstalled(voicePack.id)">✓ 已安装</span>
              <span v-else>📥 下载</span>
            </button>
          </div>
        </div>

        <!-- 下载进度条 -->
        <div v-if="isDownloading(voicePack.id)" class="mt-3">
          <div class="h-2 bg-white/20 rounded-full overflow-hidden">
            <div
              class="h-full bg-gradient-to-r from-cute-pink to-cute-purple transition-all duration-300"
              :style="{ width: `${getDownloadProgress(voicePack.id)}%` }"
            ></div>
          </div>
        </div>
      </div>
    </div>

    <!-- 本地音色包管理 -->
    <div class="mt-6 p-4 bg-white/10 rounded-xl">
      <h3 class="font-medium mb-3 text-center">已安装的音色包</h3>
      <div v-if="installedPacks.length === 0" class="text-center py-4">
        <p class="text-sm opacity-60">还没有安装任何音色包</p>
      </div>
      <div v-else class="space-y-2">
        <div
          v-for="pack in installedPacks"
          :key="pack.id"
          class="flex items-center justify-between text-sm"
        >
          <span>{{ pack.icon }} {{ pack.name }}</span>
          <button
            @click="uninstallVoicePack(pack.id)"
            class="text-red-300 hover:text-red-200 transition-colors"
          >
            卸载
          </button>
        </div>
      </div>
    </div>

    <!-- 提示信息 -->
    <div class="mt-6 p-4 bg-white/10 rounded-xl">
      <p class="text-sm text-center opacity-80">
        💡 小贴士：下载的音色包可以在播放界面中使用，让你的声音变得更加有趣！
      </p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'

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
  downloadUrl?: string
  audioBlob?: Blob
}

interface Category {
  id: string
  name: string
}

interface DownloadProgress {
  [key: string]: number
}

const emit = defineEmits<{
  voicePackInstalled: [voicePack: VoicePack]
  voicePackUninstalled: [voicePackId: string]
}>()

const selectedCategory = ref('all')
const installedPacks = ref<VoicePack[]>([])
const downloadProgress = ref<DownloadProgress>({})

const categories: Category[] = [
  { id: 'all', name: '全部' },
  { id: 'cute', name: '可爱' },
  { id: 'funny', name: '搞笑' },
  { id: 'calm', name: '温柔' },
  { id: 'energetic', name: '活泼' },
  { id: 'premium', name: 'VIP专属' }
]

const voicePacks: VoicePack[] = [
  {
    id: 'cute-cat',
    name: '猫咪音色',
    description: '软萌可爱的猫咪叫声，让爱宠感受亲切',
    icon: '🐱',
    category: 'cute',
    size: 2.5 * 1024 * 1024, // 2.5MB
    duration: '3分钟',
    rating: 4.8,
    isPremium: false
  },
  {
    id: 'dog-bark',
    name: '狗狗叫声',
    description: '友好的狗狗叫声，增加互动乐趣',
    icon: '🐶',
    category: 'cute',
    size: 3.2 * 1024 * 1024, // 3.2MB
    duration: '4分钟',
    rating: 4.6,
    isPremium: false
  },
  {
    id: 'bird-song',
    name: '鸟儿歌声',
    description: '清脆悦耳的鸟鸣，营造自然氛围',
    icon: '🐦',
    category: 'calm',
    size: 1.8 * 1024 * 1024, // 1.8MB
    duration: '5分钟',
    rating: 4.9,
    isPremium: false
  },
  {
    id: 'funny-laugh',
    name: '搞笑笑声',
    description: '幽默有趣的笑声，让氛围更轻松',
    icon: '😄',
    category: 'funny',
    size: 2.1 * 1024 * 1024, // 2.1MB
    duration: '2分钟',
    rating: 4.4,
    isPremium: false
  },
  {
    id: 'gentle-whisper',
    name: '温柔耳语',
    description: '轻柔细语的声音，安抚宠物情绪',
    icon: '🤫',
    category: 'calm',
    size: 1.5 * 1024 * 1024, // 1.5MB
    duration: '6分钟',
    rating: 4.7,
    isPremium: true
  },
  {
    id: 'playful-sounds',
    name: '玩乐音效',
    description: '活泼欢快的音效，激发宠物活力',
    icon: '🎾',
    category: 'energetic',
    size: 2.8 * 1024 * 1024, // 2.8MB
    duration: '3分钟',
    rating: 4.5,
    isPremium: true
  }
]

const filteredVoicePacks = computed(() => {
  if (selectedCategory.value === 'all') {
    return voicePacks
  }
  if (selectedCategory.value === 'premium') {
    return voicePacks.filter(pack => pack.isPremium)
  }
  return voicePacks.filter(pack => pack.category === selectedCategory.value)
})

const formatFileSize = (bytes: number): string => {
  if (bytes < 1024 * 1024) {
    return `${(bytes / 1024).toFixed(1)}KB`
  }
  return `${(bytes / (1024 * 1024)).toFixed(1)}MB`
}

const isDownloading = (packId: string): boolean => {
  return downloadProgress.value[packId] !== undefined && downloadProgress.value[packId] < 100
}

const isInstalled = (packId: string): boolean => {
  return installedPacks.value.some(pack => pack.id === packId)
}

const getDownloadProgress = (packId: string): number => {
  return downloadProgress.value[packId] || 0
}

const downloadVoicePack = async (voicePack: VoicePack) => {
  if (isInstalled(voicePack.id)) return

  // 模拟下载过程
  downloadProgress.value[voicePack.id] = 0

  const downloadInterval = setInterval(() => {
    if (downloadProgress.value[voicePack.id] < 100) {
      downloadProgress.value[voicePack.id] += Math.random() * 15
      if (downloadProgress.value[voicePack.id] > 100) {
        downloadProgress.value[voicePack.id] = 100
      }
    } else {
      clearInterval(downloadInterval)

      // 生成模拟的音频数据
      const audioData = generateMockAudioData(voicePack)
      const installedPack = { ...voicePack, audioBlob: audioData }

      installedPacks.value.push(installedPack)

      // 清理下载进度
      setTimeout(() => {
        delete downloadProgress.value[voicePack.id]
      }, 1000)

      emit('voicePackInstalled', installedPack)
    }
  }, 200)
}

const generateMockAudioData = (voicePack: VoicePack): Blob => {
  // 生成模拟的音频数据
  const samples = 44100 * 10 // 10秒的音频数据
  const buffer = new ArrayBuffer(samples * 2) // 16位音频
  const view = new DataView(buffer)

  for (let i = 0; i < samples; i++) {
    const value = Math.sin(i * 0.01) * 0.1 * 32767
    view.setInt16(i * 2, value, true)
  }

  return new Blob([buffer], { type: 'audio/wav' })
}

const uninstallVoicePack = (packId: string) => {
  const index = installedPacks.value.findIndex(pack => pack.id === packId)
  if (index > -1) {
    installedPacks.value.splice(index, 1)
    emit('voicePackUninstalled', packId)
  }
}

// 从本地存储加载已安装的音色包
onMounted(() => {
  const savedPacks = localStorage.getItem('installedVoicePacks')
  if (savedPacks) {
    try {
      installedPacks.value = JSON.parse(savedPacks)
    } catch (error) {
      console.error('Error loading installed voice packs:', error)
    }
  }
})

// 监听已安装音色包变化并保存到本地存储
const saveToLocalStorage = () => {
  localStorage.setItem('installedVoicePacks', JSON.stringify(installedPacks.value))
}

// 安装/卸载时保存到本地存储
const originalEmit = emit
const emitWithSave = (event: string, ...args: any[]) => {
  originalEmit(event as any, ...args)
  if (event === 'voicePackInstalled' || event === 'voicePackUninstalled') {
    setTimeout(saveToLocalStorage, 100)
  }
}

// 导出方法供父组件使用
defineExpose({
  installedPacks,
  uninstallVoicePack
})
</script>