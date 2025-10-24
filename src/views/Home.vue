<template>
  <div
    class="min-h-screen bg-gradient-to-br from-cute-pink via-cute-purple to-cute-blue"
  >
    <!-- Header -->
    <header class="p-6 text-center">
      <h1
        class="text-4xl md:text-6xl font-bold text-white mb-2 animate-bounce-slow"
      >
        🐾 聆心宝 🐾
      </h1>
      <p class="text-white text-lg md:text-xl opacity-90">
        让你的声音时刻陪伴爱宠，温暖它们的每一天
      </p>
    </header>

    <!-- Main Content -->
    <main class="container mx-auto px-4 pb-8">
      <div class="grid md:grid-cols-2 lg:grid-cols-2 gap-8 max-w-6xl mx-auto">
        <!-- 声音录制区域 -->
        <VoiceRecorder
          @voice-saved="handleVoiceSaved"
          @voice-uploaded="handleVoiceUploaded"
        />

        <!-- 语音播放区域 -->
        <VoicePlayer
          :saved-voices="savedVoices"
          :installed-packs="installedVoicePacks"
          :cloned-voices="clonedVoices"
        />
      </div>

      <!-- 高级功能区 -->
      <div class="mt-8 grid md:grid-cols-2 gap-8 max-w-6xl mx-auto">
        <!-- 语音克隆工作室 -->
        <VoiceCloner
          :uploaded-voices="uploadedVoices"
          @cloned-voice-saved="handleClonedVoiceSaved"
        />

        <!-- 音色下载区域 -->
        <VoiceDownloader
          @voice-pack-installed="handleVoicePackInstalled"
          @voice-pack-uninstalled="handleVoicePackUninstalled"
          ref="voiceDownloader"
        />
      </div>

      <!-- 定时播放区域 -->
      <div class="mt-8 max-w-6xl mx-auto">
        <SchedulePlayer
          :saved-voices="savedVoices"
          :uploaded-voices="uploadedVoices"
          :installed-packs="installedVoicePacks"
          :cloned-voices="clonedVoices"
        />
      </div>
    </main>

    <!-- Footer -->
    <footer class="text-center py-6 text-white opacity-80">
      <p class="text-sm">Made with 💜 for all the cute pets out there</p>
    </footer>
  </div>
</template>

<script setup lang="ts">
import { ref } from "vue";
import VoiceRecorder from "@/components/VoiceRecorder.vue";
import VoicePlayer from "@/components/VoicePlayer.vue";
import SchedulePlayer from "@/components/SchedulePlayer.vue";
import VoiceDownloader from "@/components/VoiceDownloader.vue";
import VoiceCloner from "@/components/VoiceCloner.vue";

interface SavedVoice {
  id: string;
  name: string;
  blob: Blob;
  timestamp: number;
  fileId?: string; // 智谱AI返回的文件ID
}

interface VoicePack {
  id: string;
  name: string;
  description: string;
  icon: string;
  category: string;
  size: number;
  duration: string;
  rating: number;
  isPremium: boolean;
  audioBlob?: Blob;
}

interface ClonedVoice {
  id: string;
  name: string;
  originalText: string;
  audioUrl: string;
  audioBlob?: Blob;
  timestamp: number;
  fileId?: string;
}

const savedVoices = ref<SavedVoice[]>([]);
const uploadedVoices = ref<SavedVoice[]>([]); // 已上传到智谱AI的声音
const installedVoicePacks = ref<VoicePack[]>([]);
const clonedVoices = ref<ClonedVoice[]>([]);
const voiceDownloader = ref<InstanceType<typeof VoiceDownloader>>();

const handleVoiceSaved = (voice: SavedVoice) => {
  savedVoices.value.push(voice);
};

const handleVoiceUploaded = (voice: SavedVoice) => {
  if (voice.fileId) {
    uploadedVoices.value.push(voice);
    console.log('声音已上传到智谱AI:', voice.name, 'fileId:', voice.fileId);
  }
};

const handleVoicePackInstalled = (voicePack: VoicePack) => {
  installedVoicePacks.value.push(voicePack);
};

const handleVoicePackUninstalled = (packId: string) => {
  const index = installedVoicePacks.value.findIndex(
    (pack) => pack.id === packId
  );
  if (index > -1) {
    installedVoicePacks.value.splice(index, 1);
  }
};

const handleClonedVoiceSaved = (clonedVoice: ClonedVoice) => {
  clonedVoices.value.push(clonedVoice);
};
</script>
