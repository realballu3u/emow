<template>
  <div class="glass-effect rounded-3xl p-8 text-white">
    <div class="text-center mb-6">
      <div class="text-6xl mb-4 floating">🎤</div>
      <h2 class="text-2xl font-bold mb-2">录制主人声音</h2>
      <p class="opacity-80">点击下方按钮开始录制你的声音</p>
    </div>

    <!-- 录音控制 -->
    <div class="flex justify-center mb-6">
      <button
        @click="toggleRecording"
        :disabled="isProcessing"
        class="relative group"
      >
        <div
          :class="[
            'w-24 h-24 rounded-full flex items-center justify-center transition-all duration-300',
            isRecording
              ? 'bg-red-500 animate-pulse shadow-lg shadow-red-500/50'
              : 'bg-white text-purple-600 hover:scale-110 hover:shadow-xl',
          ]"
        >
          <div class="text-center">
            <div class="text-3xl mb-1">
              {{ isRecording ? "⏹️" : "🎤" }}
            </div>
            <p class="text-sm mt-1 font-medium">
              {{ isRecording ? "停止" : "开始" }}
            </p>
          </div>
        </div>
      </button>
    </div>

    <!-- 录音状态 -->
    <div v-if="isRecording" class="text-center mb-6">
      <div class="flex items-center justify-center space-x-2">
        <div class="w-3 h-3 bg-red-500 rounded-full animate-pulse"></div>
        <span class="text-lg">录制中... {{ formatTime(recordingTime) }}</span>
      </div>
      <div class="mt-2">
        <audio-wave :level="audioLevel" />
      </div>
    </div>

    <!-- 录音完成后的操作 -->
    <div v-if="audioBlob && !isRecording" class="space-y-4">
      <div class="bg-white/10 rounded-xl p-4">
        <audio :src="audioUrl" controls class="w-full" />
      </div>

      <div class="space-y-3">
        <input
          v-model="voiceName"
          type="text"
          placeholder="给这个声音起个名字吧~"
          class="w-full px-4 py-3 rounded-xl bg-white/20 border border-white/30 placeholder-white/60 text-white focus:outline-none focus:ring-2 focus:ring-white/50"
        />

        <button
          @click="saveVoice"
          :disabled="!voiceName.trim() || isProcessing"
          class="w-full py-3 px-6 bg-gradient-to-r from-cute-pink to-cute-purple text-white rounded-xl font-medium hover:shadow-lg transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          <span
            v-if="isProcessing && uploadStatus === 'uploading'"
            class="flex items-center justify-center"
          >
            <div
              class="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin mr-2"
            ></div>
            上传中... {{ uploadProgress }}%
          </span>
          <span
            v-else-if="isProcessing && uploadStatus === 'success'"
            class="flex items-center justify-center"
          >
            <span class="text-xl mr-2">✅</span>
            上传成功！
          </span>
          <span
            v-else-if="isProcessing && uploadStatus === 'error'"
            class="flex items-center justify-center"
          >
            <span class="text-xl mr-2">❌</span>
            本地保存成功
          </span>
          <span
            v-else-if="isProcessing"
            class="flex items-center justify-center"
          >
            <div
              class="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin mr-2"
            ></div>
            保存中...
          </span>
          <span v-else>💾 保存声音</span>
        </button>

        <!-- 上传进度条 -->
        <div v-if="uploadStatus === 'uploading'" class="mt-3">
          <div class="flex items-center justify-between text-sm mb-1">
            <span>上传到智谱AI...</span>
            <span>{{ uploadProgress }}%</span>
          </div>
          <div class="h-2 bg-white/20 rounded-full overflow-hidden">
            <div
              class="h-full bg-gradient-to-r from-cute-blue to-cute-purple transition-all duration-300"
              :style="{ width: `${uploadProgress}%` }"
            ></div>
          </div>
        </div>

        <!-- 上传状态提示 -->
        <div
          v-if="uploadStatus === 'success'"
          class="mt-3 p-3 bg-green-500/20 rounded-lg text-green-200 text-sm"
        >
          ✅ 声音已成功上传到智谱AI平台！
        </div>

        <div
          v-if="uploadStatus === 'error' && uploadError"
          class="mt-3 p-3 bg-red-500/20 rounded-lg text-red-200 text-sm"
        >
          ⚠️ {{ uploadError }}（已本地保存）
        </div>
      </div>
    </div>

    <!-- API配置警告 -->
    <div
      v-if="!isApiConfigured"
      class="mt-6 p-4 bg-yellow-500/20 rounded-lg text-yellow-200 text-sm"
    >
      <p class="text-center">⚠️ 智谱AI API Token未配置，声音将只保存到本地</p>
      <p class="text-xs text-center opacity-80 mt-1">
        请在 src/config/api.ts 中设置您的API Token
      </p>
    </div>

    <!-- 提示信息 -->
    <div class="mt-6 p-4 bg-white/10 rounded-xl">
      <p class="text-sm text-center opacity-80">
        💡 小贴士：录制的声音会保存到本地{{
          isApiConfigured ? "并上传到智谱AI云端存储" : ""
        }}
      </p>
      <p class="text-xs text-center opacity-60 mt-1">
        可以录下你对爱宠说的话，比如"宝贝，要乖乖吃饭哦~"
      </p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from "vue";
import AudioWave from "./AudioWave.vue";
import { API_CONFIG } from "../config/api";

const emit = defineEmits<{
  voiceSaved: [
    voice: { id: string; name: string; blob: Blob; timestamp: number }
  ];
  voiceUploaded: [
    voice: { id: string; name: string; blob: Blob; timestamp: number; fileId: string }
  ];
}>();

const isRecording = ref(false);
const isProcessing = ref(false);
const audioBlob = ref<Blob | null>(null);
const audioUrl = ref<string>("");
const voiceName = ref("");
const recordingTime = ref(0);
const audioLevel = ref(0);
const uploadProgress = ref(0);
const uploadStatus = ref<"idle" | "uploading" | "success" | "error">("idle");
const uploadError = ref<string>("");

// 检查API配置状态
const isApiConfigured = API_CONFIG.isConfigured();

let mediaRecorder: MediaRecorder | null = null;
let audioChunks: Blob[] = [];
let recordingInterval: number | null = null;
let audioContext: AudioContext | null = null;
let analyser: AnalyserNode | null = null;
let microphone: MediaStreamAudioSourceNode | null = null;
let levelUpdateInterval: number | null = null;

const formatTime = (seconds: number): string => {
  const mins = Math.floor(seconds / 60);
  const secs = seconds % 60;
  return `${mins.toString().padStart(2, "0")}:${secs
    .toString()
    .padStart(2, "0")}`;
};

const startRecording = async () => {
  try {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: true });

    // 设置音频分析
    audioContext = new AudioContext();
    analyser = audioContext.createAnalyser();
    microphone = audioContext.createMediaStreamSource(stream);
    microphone.connect(analyser);
    analyser.fftSize = 256;

    // 更新音频级别
    levelUpdateInterval = setInterval(() => {
      if (analyser) {
        const dataArray = new Uint8Array(analyser.frequencyBinCount);
        analyser.getByteFrequencyData(dataArray);
        const average = dataArray.reduce((a, b) => a + b) / dataArray.length;
        audioLevel.value = average / 255;
      }
    }, 100);

    // 开始录音
    mediaRecorder = new MediaRecorder(stream);
    audioChunks = [];

    mediaRecorder.ondataavailable = (event) => {
      if (event.data.size > 0) {
        audioChunks.push(event.data);
      }
    };

    mediaRecorder.onstop = () => {
      const blob = new Blob(audioChunks, { type: "audio/wav" });
      audioBlob.value = blob;
      audioUrl.value = URL.createObjectURL(blob);

      // 清理
      stream.getTracks().forEach((track) => track.stop());
      if (levelUpdateInterval) {
        clearInterval(levelUpdateInterval);
      }
      if (audioContext) {
        audioContext.close();
      }
    };

    mediaRecorder.start();
    isRecording.value = true;
    recordingTime.value = 0;

    // 开始计时
    recordingInterval = setInterval(() => {
      recordingTime.value++;
    }, 1000);
  } catch (error) {
    console.error("Error starting recording:", error);
    alert("无法访问麦克风，请检查权限设置");
  }
};

const stopRecording = () => {
  if (mediaRecorder && isRecording.value) {
    mediaRecorder.stop();
    isRecording.value = false;

    if (recordingInterval) {
      clearInterval(recordingInterval);
    }
  }
};

const toggleRecording = () => {
  if (isRecording.value) {
    stopRecording();
  } else {
    startRecording();
  }
};

const uploadToZhipuAI = async (
  audioBlob: Blob,
  voiceName: string
): Promise<string> => {
  return new Promise((resolve, reject) => {
    // 检查API配置
    if (!API_CONFIG.isConfigured()) {
      uploadError.value =
        "API Token未配置，请在config/api.ts中设置您的智谱AI Token";
      uploadStatus.value = "error";
      reject(new Error("API Token未配置"));
      return;
    }

    const formData = new FormData();

    // 创建文件对象
    const file = new File([audioBlob], `${voiceName}_${Date.now()}.wav`, {
      type: "audio/wav",
    });

    formData.append("purpose", "voice-clone-input");
    formData.append("file", file);

    const xhr = new XMLHttpRequest();

    // 监听上传进度
    xhr.upload.addEventListener("progress", (event) => {
      if (event.lengthComputable) {
        uploadProgress.value = Math.round((event.loaded / event.total) * 100);
      }
    });

    // 监听完成
    xhr.addEventListener("load", () => {
      if (xhr.status === 200) {
        try {
          const response = JSON.parse(xhr.responseText);
          console.log("上传成功:", response);
          uploadStatus.value = "success";
          // 返回file_id
          const fileId = response.id || response.file_id;
          resolve(fileId);
        } catch (error) {
          console.error("解析响应失败:", error);
          uploadError.value = "响应解析失败";
          uploadStatus.value = "error";
          reject(new Error("响应解析失败"));
        }
      } else {
        console.error("上传失败:", xhr.status, xhr.responseText);
        uploadError.value = `上传失败: ${xhr.status}`;
        uploadStatus.value = "error";
        reject(new Error(`上传失败: ${xhr.status}`));
      }
    });

    // 监听错误
    xhr.addEventListener("error", () => {
      console.error("网络错误");
      uploadError.value = "网络连接错误";
      uploadStatus.value = "error";
      reject(new Error("网络连接错误"));
    });

    // 设置请求头并发送
    xhr.open("POST", API_CONFIG.getUploadUrl());
    xhr.setRequestHeader("Authorization", API_CONFIG.getAuthHeader());
    xhr.send(formData);
  });
};

const saveVoice = async () => {
  if (!audioBlob.value || !voiceName.value.trim()) return;

  isProcessing.value = true;
  uploadStatus.value = "idle";
  uploadProgress.value = 0;
  uploadError.value = "";

  try {
    // 先保存到本地
    const voice = {
      id: Date.now().toString(),
      name: voiceName.value.trim(),
      blob: audioBlob.value,
      timestamp: Date.now(),
    };

    emit("voiceSaved", voice);

    // 上传到智谱AI
    uploadStatus.value = "uploading";
    const fileId = await uploadToZhipuAI(audioBlob.value, voiceName.value.trim());

    // 上传成功，发出包含file_id的事件
    const voiceWithFileId = {
      ...voice,
      fileId: fileId
    };
    emit("voiceUploaded", voiceWithFileId);

    // 上传成功后稍等再重置状态
    setTimeout(() => {
      audioBlob.value = null;
      audioUrl.value = "";
      voiceName.value = "";
      recordingTime.value = 0;
      audioLevel.value = 0;
      isProcessing.value = false;
      uploadStatus.value = "idle";
      uploadProgress.value = 0;
      uploadError.value = "";
    }, 2000);
  } catch (error) {
    console.error("保存声音失败:", error);
    // 即使上传失败，也保留本地保存
    setTimeout(() => {
      audioBlob.value = null;
      audioUrl.value = "";
      voiceName.value = "";
      recordingTime.value = 0;
      audioLevel.value = 0;
      isProcessing.value = false;
      uploadStatus.value = "idle";
      uploadProgress.value = 0;
      uploadError.value = "";
    }, 2000);
  }
};

onUnmounted(() => {
  if (isRecording.value) {
    stopRecording();
  }
  if (levelUpdateInterval) {
    clearInterval(levelUpdateInterval);
  }
  if (audioContext) {
    audioContext.close();
  }
});
</script>
