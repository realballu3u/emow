<template>
  <div class="flex items-center justify-center space-x-1 h-16">
    <div
      v-for="(bar, index) in bars"
      :key="index"
      :style="{ height: `${bar.height}%` }"
      class="w-1 bg-white rounded-full transition-all duration-100"
    ></div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, watch } from 'vue'

interface Bar {
  height: number
}

const props = defineProps<{
  level: number
}>()

const bars = ref<Bar[]>(Array(20).fill(null).map(() => ({ height: 20 })))

let animationInterval: number | null = null

const animateBars = () => {
  bars.value = bars.value.map(bar => {
    if (props.level > 0.1) {
      return {
        height: Math.max(20, Math.random() * 100 * props.level)
      }
    } else {
      return {
        height: Math.max(20, bar.height * 0.8)
      }
    }
  })
}

onMounted(() => {
  animationInterval = setInterval(animateBars, 100)
})

onUnmounted(() => {
  if (animationInterval) {
    clearInterval(animationInterval)
  }
})

watch(() => props.level, animateBars)
</script>