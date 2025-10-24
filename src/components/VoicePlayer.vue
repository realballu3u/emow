<template>
  <div class="glass-effect rounded-3xl p-8 text-white">
    <div class="text-center mb-6">
      <div class="text-6xl mb-4 animate-wiggle">🔊</div>
      <h2 class="text-2xl font-bold mb-2">播放声音</h2>
      <p class="opacity-80">选择录制好的声音或音色包播放给爱宠听</p>
    </div>

    <!-- 标签切换 -->
    <div class="flex justify-center mb-6">
      <div class="bg-white/10 rounded-full p-1">
        <button
          @click="activeTab = 'recorded'"
          :class="[
            'px-3 py-2 rounded-full text-sm font-medium transition-all duration-300',
            activeTab === 'recorded'
              ? 'bg-white text-purple-600'
              : 'text-white/80 hover:text-white'
          ]"
        >
          录制的声音
        </button>
        <button
          @click="activeTab = 'voicepacks'"
          :class="[
            'px-3 py-2 rounded-full text-sm font-medium transition-all duration-300',
            activeTab === 'voicepacks'
              ? 'bg-white text-purple-600'
              : 'text-white/80 hover:text-white'
          ]"
        >
          音色包
        </button>
        <button
          @click="activeTab = 'cloned'"
          :class="[
            'px-3 py-2 rounded-full text-sm font-medium transition-all duration-300',
            activeTab === 'cloned'
              ? 'bg-white text-purple-600'
              : 'text-white/80 hover:text-white'
          ]"
        >
          克隆语音
        </button>
      </div>
    </div>

    <!-- 录制的声音列表 -->
    <div v-if="activeTab === 'recorded'">
      <div v-if="savedVoices.length === 0" class="text-center py-12">
        <div class="text-4xl mb-4 opacity-60">📭</div>
        <p class="opacity-80">还没有录制任何声音</p>
        <p class="text-sm opacity-60 mt-2">快去左侧录制你的声音吧~</p>
      </div>

      <div v-else class="space-y-4">
        <div
          v-for="voice in savedVoices"
          :key="voice.id"
          class="bg-white/10 rounded-xl p-4 hover:bg-white/20 transition-all duration-300"
        >
          <div class="flex items-center justify-between mb-3">
            <div>
              <h3 class="font-medium text-lg">{{ voice.name }}</h3>
              <p class="text-sm opacity-60">
                {{ formatDate(voice.timestamp) }}
              </p>
            </div>
            <div class="flex space-x-2">
              <button
                @click="playVoice(voice)"
                :disabled="isPlaying === `voice-${voice.id}`"
                class="p-3 bg-cute-pink/20 hover:bg-cute-pink/30 rounded-lg transition-colors"
              >
                <span v-if="isPlaying !== `voice-${voice.id}`" class="text-xl">▶️</span>
                <span v-else class="text-xl animate-pulse">⏸️</span>
              </button>
              <button
                @click="deleteVoice(voice.id)"
                class="p-3 bg-red-500/20 hover:bg-red-500/30 rounded-lg transition-colors"
              >
                <span class="text-xl">🗑️</span>
              </button>
            </div>
          </div>

          <audio
            :ref="`audio-voice-${voice.id}`"
            :src="getVoiceUrl(voice)"
            @ended="() => isPlaying = null"
            class="hidden"
          />

          <!-- 播放进度条 -->
          <div v-if="isPlaying === `voice-${voice.id}`" class="mt-3">
            <div class="h-2 bg-white/20 rounded-full overflow-hidden">
              <div
                class="h-full bg-gradient-to-r from-cute-pink to-cute-purple transition-all duration-300"
                :style="{ width: `${playProgress}%` }"
              ></div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 音色包列表 -->
    <div v-if="activeTab === 'voicepacks'">
      <div v-if="installedPacks.length === 0" class="text-center py-12">
        <div class="text-4xl mb-4 opacity-60">📦</div>
        <p class="opacity-80">还没有下载任何音色包</p>
        <p class="text-sm opacity-60 mt-2">去音色下载中心下载有趣的音色包吧~</p>
      </div>

      <div v-else class="space-y-4">
        <div
          v-for="pack in installedPacks"
          :key="pack.id"
          class="bg-white/10 rounded-xl p-4 hover:bg-white/20 transition-all duration-300"
        >
          <div class="flex items-center justify-between mb-3">
            <div>
              <div class="flex items-center">
                <span class="text-2xl mr-2">{{ pack.icon }}</span>
                <h3 class="font-medium text-lg">{{ pack.name }}</h3>
                <span v-if="pack.isPremium" class="ml-2 px-2 py-1 bg-yellow-500/20 text-yellow-300 text-xs rounded-full">
                  VIP
                </span>
              </div>
              <p class="text-sm opacity-60 mt-1">{{ pack.description }}</p>
            </div>
            <div class="flex space-x-2">
              <button
                @click="playVoicePack(pack)"
                :disabled="isPlaying === `pack-${pack.id}`"
                class="p-3 bg-cute-pink/20 hover:bg-cute-pink/30 rounded-lg transition-colors"
              >
                <span v-if="isPlaying !== `pack-${pack.id}`" class="text-xl">▶️</span>
                <span v-else class="text-xl animate-pulse">⏸️</span>
              </button>
            </div>
          </div>

          <audio
            :ref="`audio-pack-${pack.id}`"
            :src="getVoicePackUrl(pack)"
            @ended="() => isPlaying = null"
            class="hidden"
          />

          <!-- 播放进度条 -->
          <div v-if="isPlaying === `pack-${pack.id}`" class="mt-3">
            <div class="h-2 bg-white/20 rounded-full overflow-hidden">
              <div
                class="h-full bg-gradient-to-r from-cute-pink to-cute-purple transition-all duration-300"
                :style="{ width: `${playProgress}%` }"
              ></div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 克隆语音列表 -->
    <div v-if="activeTab === 'cloned'">
      <div v-if="!clonedVoices || clonedVoices.length === 0" class="text-center py-12">
        <div class="text-4xl mb-4 opacity-60">🎭</div>
        <p class="opacity-80">还没有克隆任何语音</p>
        <p class="text-sm opacity-60 mt-2">去语音克隆工作室创建个性化语音吧~</p>
      </div>

      <div v-else class="space-y-4">
        <div
          v-for="cloned in clonedVoices"
          :key="cloned.id"
          class="bg-white/10 rounded-xl p-4 hover:bg-white/20 transition-all duration-300"
        >
          <div class="flex items-center justify-between mb-3">
            <div class="flex-1">
              <div class="flex items-center mb-2">
                <span class="text-2xl mr-2">✨</span>
                <h3 class="font-medium text-lg">{{ cloned.name }}</h3>
                <span class="ml-2 px-2 py-1 bg-purple-500/20 text-purple-300 text-xs rounded-full">
                  AI克隆
                </span>
              </div>
              <p class="text-sm opacity-80 mb-1">原文: {{ cloned.originalText }}</p>
              <p class="text-xs opacity-60">
                {{ formatCloneDate(cloned.timestamp) }}
              </p>
            </div>
            <div class="flex space-x-2">
              <button
                @click="playClonedVoice(cloned)"
                :disabled="isPlaying === `cloned-${cloned.id}`"
                class="p-3 bg-purple-500/20 hover:bg-purple-500/30 rounded-lg transition-colors"
              >
                <span v-if="isPlaying !== `cloned-${cloned.id}`" class="text-xl">▶️</span>
                <span v-else class="text-xl animate-pulse">⏸️</span>
              </button>
              <button
                @click="deleteClonedVoice(cloned.id)"
                class="p-3 bg-red-500/20 hover:bg-red-500/30 rounded-lg transition-colors"
              >
                <span class="text-xl">🗑️</span>
              </button>
            </div>
          </div>

          <audio
            :ref="`audio-cloned-${cloned.id}`"
            :src="cloned.audioUrl"
            @ended="() => isPlaying = null"
            class="hidden"
          />

          <!-- 播放进度条 -->
          <div v-if="isPlaying === `cloned-${cloned.id}`" class="mt-3">
            <div class="h-2 bg-white/20 rounded-full overflow-hidden">
              <div
                class="h-full bg-gradient-to-r from-purple-500 to-pink-500 transition-all duration-300"
                :style="{ width: `${playProgress}%` }"
              ></div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 快捷播放提示 -->
    <div class="mt-6 p-4 bg-white/10 rounded-xl">
      <p class="text-sm text-center opacity-80">
        🎯 小贴士：可以设置定时播放，让声音在特定时间自动播放
      </p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

interface SavedVoice {
  id: string
  name: string
  blob: Blob
  timestamp: number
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
  installedPacks: VoicePack[]
  clonedVoices?: ClonedVoice[]
}>()

const activeTab = ref<'recorded' | 'voicepacks' | 'cloned'>('recorded')
const isPlaying = ref<string | null>(null)
const playProgress = ref(0)
const audioUrls = ref<Map<string, string>>(new Map())
const voicePackUrls = ref<Map<string, string>>(new Map())

const formatDate = (timestamp: number): string => {
  const date = new Date(timestamp)
  return date.toLocaleString('zh-CN', {
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  })
}

const formatCloneDate = (timestamp: number): string => {
  const date = new Date(timestamp)
  return date.toLocaleString('zh-CN', {
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  })
}

const getVoiceUrl = (voice: SavedVoice): string => {
  if (!audioUrls.value.has(voice.id)) {
    const url = URL.createObjectURL(voice.blob)
    audioUrls.value.set(voice.id, url)
  }
  return audioUrls.value.get(voice.id)!
}

const getVoicePackUrl = (pack: VoicePack): string => {
  if (!voicePackUrls.value.has(pack.id)) {
    if (pack.audioBlob) {
      const url = URL.createObjectURL(pack.audioBlob)
      voicePackUrls.value.set(pack.id, url)
    } else {
      voicePackUrls.value.set(pack.id, '')
    }
  }
  return voicePackUrls.value.get(pack.id)!
}

const playVoice = (voice: SavedVoice) => {
  const audioElement = document.querySelector(`audio[ref="audio-voice-${voice.id}"]`) as HTMLAudioElement

  if (!audioElement) return

  if (isPlaying.value === `voice-${voice.id}`) {
    audioElement.pause()
    isPlaying.value = null
    return
  }

  // 停止其他播放
  document.querySelectorAll('audio').forEach(audio => {
    audio.pause()
  })

  audioElement.play()
  isPlaying.value = `voice-${voice.id}`
  playProgress.value = 0

  // 更新进度条
  const updateProgress = () => {
    if (audioElement.duration) {
      playProgress.value = (audioElement.currentTime / audioElement.duration) * 100
    }
    if (isPlaying.value === `voice-${voice.id}`) {
      requestAnimationFrame(updateProgress)
    }
  }
  updateProgress()
}

const playVoicePack = (pack: VoicePack) => {
  const audioElement = document.querySelector(`audio[ref="audio-pack-${pack.id}"]`) as HTMLAudioElement

  if (!audioElement || !pack.audioBlob) return

  if (isPlaying.value === `pack-${pack.id}`) {
    audioElement.pause()
    isPlaying.value = null
    return
  }

  // 停止其他播放
  document.querySelectorAll('audio').forEach(audio => {
    audio.pause()
  })

  audioElement.play()
  isPlaying.value = `pack-${pack.id}`
  playProgress.value = 0

  // 更新进度条
  const updateProgress = () => {
    if (audioElement.duration) {
      playProgress.value = (audioElement.currentTime / audioElement.duration) * 100
    }
    if (isPlaying.value === `pack-${pack.id}`) {
      requestAnimationFrame(updateProgress)
    }
  }
  updateProgress()
}

const playClonedVoice = (cloned: ClonedVoice) => {
  const audioElement = document.querySelector(`audio[ref="audio-cloned-${cloned.id}"]`) as HTMLAudioElement

  if (!audioElement) return

  if (isPlaying.value === `cloned-${cloned.id}`) {
    audioElement.pause()
    isPlaying.value = null
    return
  }

  // 停止其他播放
  document.querySelectorAll('audio').forEach(audio => audio.pause())

  audioElement.play()
  isPlaying.value = `cloned-${cloned.id}`
  playProgress.value = 0

  // 更新进度条
  const updateProgress = () => {
    if (audioElement.duration) {
      playProgress.value = (audioElement.currentTime / audioElement.duration) * 100
    }
    if (isPlaying.value === `cloned-${cloned.id}`) {
      requestAnimationFrame(updateProgress)
    }
  }
  updateProgress()
}

const deleteVoice = (voiceId: string) => {
  if (confirm('确定要删除这个声音吗？')) {
    const url = audioUrls.value.get(voiceId)
    if (url) {
      URL.revokeObjectURL(url)
      audioUrls.value.delete(voiceId)
    }
  }
}

const deleteClonedVoice = (clonedId: string) => {
  if (confirm('确定要删除这个克隆语音吗？')) {
    const cloned = props.clonedVoices?.find((c: ClonedVoice) => c.id === clonedId)
    if (cloned?.audioUrl.startsWith('blob:')) {
      URL.revokeObjectURL(cloned.audioUrl)
    }
  }
}
</script>