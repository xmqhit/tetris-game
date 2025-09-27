<template>
  <div id="app">
    <TetrisGame />
  </div>
</template>

<script setup>
import TetrisGame from './components/TetrisGame.vue'
</script>

<style>
#app {
  width: 100%;
  height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}
</style>