<template>
  <div class="tetris-game">
    <div class="game-container">
      <!-- 移动端顶部信息栏 -->
      <div class="mobile-header">
        <div class="score-mobile">得分: {{ score }}</div>
        <div class="level-mobile">等级: {{ level }}</div>
        <div class="lines-mobile">行数: {{ lines }}</div>
        <button @click="togglePause" class="pause-btn-mobile">
          {{ paused ? '继续' : '暂停' }}
        </button>
      </div>
      
      <!-- 移动端难度设置 -->
      <div class="mobile-difficulty">
        <span class="difficulty-label">难度:</span>
        <div class="mobile-difficulty-buttons">
          <button 
            v-for="diff in difficulties" 
            :key="diff.level"
            @click="setDifficulty(diff.level)"
            :class="['mobile-diff-btn', { active: difficulty === diff.level }]"
          >
            {{ diff.name }}
          </button>
        </div>
      </div>
      
      <div class="game-info">
        <h1>俄罗斯方块</h1>
        <div class="score-info">
          <div class="score">得分: {{ score }}</div>
          <div class="level">等级: {{ level }}</div>
          <div class="lines">行数: {{ lines }}</div>
        </div>
        <div class="next-piece">
          <h3>下一个:</h3>
          <div class="next-preview">
            <div 
              v-for="(row, rowIndex) in nextTetromino.shape" 
              :key="rowIndex"
              class="preview-row"
            >
              <div 
                v-for="(cell, colIndex) in row" 
                :key="colIndex"
                class="preview-cell"
                :style="{ backgroundColor: cell ? nextTetromino.color : 'transparent' }"
              ></div>
            </div>
          </div>
        </div>
        <div class="difficulty-settings">
          <h3>难度设置:</h3>
          <div class="difficulty-buttons">
            <button 
              v-for="diff in difficulties" 
              :key="diff.level"
              @click="setDifficulty(diff.level)"
              :class="['difficulty-btn', { active: difficulty === diff.level }]"
            >
              {{ diff.name }}
            </button>
          </div>
          <div class="difficulty-info">
            <div class="difficulty-desc">{{ currentDifficultyDesc }}</div>
          </div>
        </div>
        
        <div class="controls">
          <h3>控制说明:</h3>
          <div class="control-item desktop-only">←→ 左右移动</div>
          <div class="control-item desktop-only">↓ 加速下落</div>
          <div class="control-item desktop-only">↑ 旋转</div>
          <div class="control-item desktop-only">空格 暂停/继续</div>
          <div class="control-item mobile-only">左右滑动: 移动</div>
          <div class="control-item mobile-only">向下滑动: 快速下落</div>
          <div class="control-item mobile-only">点击游戏板: 旋转</div>
          <div class="control-item mobile-only">使用下方按钮控制</div>
        </div>
      </div>
      
      <div class="game-board"
           @touchstart="handleTouchStart"
           @touchmove="handleTouchMove"
           @touchend="handleTouchEnd"
           @click="handleBoardClick">
        <div 
          v-for="(row, rowIndex) in displayBoard" 
          :key="rowIndex"
          class="board-row"
        >
          <div 
            v-for="(cell, colIndex) in row" 
            :key="colIndex"
            class="board-cell"
            :style="{ backgroundColor: cell || 'transparent' }"
          ></div>
        </div>
        
        <div v-if="gameOver" class="game-over">
          <div class="game-over-content">
            <h2>游戏结束</h2>
            <p>最终得分: {{ score }}</p>
            <button @click="restartGame" class="restart-button">重新开始</button>
          </div>
        </div>
        
        <div v-if="paused && !gameOver" class="paused">
          <div class="paused-content">
            <h2>游戏暂停</h2>
            <p>按空格键继续</p>
          </div>
        </div>
      </div>
      
      <!-- 移动端虚拟控制按钮 -->
      <div class="mobile-controls">
        <div class="control-row">
          <button @click="moveTetromino(-1, 0)" class="control-btn move-btn">
            <span>←</span>
          </button>
          <button @click="rotate" class="control-btn rotate-btn">
            <span>旋转</span>
          </button>
          <button @click="moveTetromino(1, 0)" class="control-btn move-btn">
            <span>→</span>
          </button>
        </div>
        <div class="control-row">
          <button @click="drop" class="control-btn drop-btn">
            <span>↓ 下落</span>
          </button>
          <button @click="togglePause" class="control-btn pause-btn">
            <span>{{ paused ? '继续' : '暂停' }}</span>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { 
  createBoard, 
  getRandomTetromino, 
  rotateTetromino, 
  isValidMove, 
  placeTetromino, 
  clearLines,
  findFallDistance,
  BOARD_WIDTH,
  BOARD_HEIGHT
} from '../utils/tetris.js'

// 难度设置
const difficulties = ref([
  { level: 1, name: '入门', speed: 2000, desc: '超慢速度，轻松入门' },
  { level: 2, name: '简单', speed: 1500, desc: '慢速下落，适合新手' },
  { level: 3, name: '普通', speed: 1000, desc: '正常速度，平衡体验' },
  { level: 4, name: '困难', speed: 600, desc: '快速下落，挑战高手' },
  { level: 5, name: '极难', speed: 300, desc: '极速下落，专家模式' }
])

const difficulty = ref(1) // 默认入门难度

// 游戏状态
const board = ref(createBoard())
const currentTetromino = ref(getRandomTetromino())
const nextTetromino = ref(getRandomTetromino())
const currentX = ref(Math.floor(BOARD_WIDTH / 2) - 1)
const currentY = ref(0)
const score = ref(0)
const level = ref(1)
const lines = ref(0)
const gameOver = ref(false)
const paused = ref(false)
const dropTime = ref(2000)
const autoFallEnabled = ref(true) // 自动下掉开关
const preventAutoFall = ref(false) // 防止新方块立即下掉
let gameLoop = null
let autoFallLoop = null

// 移动端触摸控制状态
const touchState = reactive({
  startX: 0,
  startY: 0,
  startTime: 0,
  isMoving: false,
  threshold: 30, // 滑动阈值
  tapThreshold: 300 // 点击时间阈值
})

// 计算当前难度描述
const currentDifficultyDesc = computed(() => {
  const diff = difficulties.value.find(d => d.level === difficulty.value)
  return diff ? diff.desc : ''
})

// 计算显示的游戏板（包含当前下落的方块）
const displayBoard = computed(() => {
  if (gameOver.value || paused.value) {
    return board.value
  }
  
  return placeTetromino(
    board.value,
    currentTetromino.value,
    currentX.value,
    currentY.value
  )
})

// 移动方块
function moveTetromino(dx, dy) {
  if (gameOver.value || paused.value) return
  
  const newX = currentX.value + dx
  const newY = currentY.value + dy
  
  if (isValidMove(board.value, currentTetromino.value, newX, newY)) {
    currentX.value = newX
    currentY.value = newY
    
    // 横向移动后检查自动下掉（但有延迟）
    if (dx !== 0 && !preventAutoFall.value) {
      setTimeout(() => checkAutoFall(), 200)
    }
    
    return true
  }
  return false
}

// 旋转方块
function rotate() {
  if (gameOver.value || paused.value) return
  
  const rotated = { ...currentTetromino.value }
  rotated.shape = rotateTetromino(currentTetromino.value.shape)
  
  if (isValidMove(board.value, rotated, currentX.value, currentY.value)) {
    currentTetromino.value = rotated
    // 旋转后检查自动下掉（但有延迟）
    if (!preventAutoFall.value) {
      setTimeout(() => checkAutoFall(), 200)
    }
  }
}

// 设置难度
function setDifficulty(level) {
  if (gameOver.value || paused.value) {
    difficulty.value = level
    const diff = difficulties.value.find(d => d.level === level)
    if (diff) {
      dropTime.value = diff.speed
    }
  } else {
    // 游戏进行中，暂停后设置难度
    paused.value = true
    stopGameLoop()
    difficulty.value = level
    const diff = difficulties.value.find(d => d.level === level)
    if (diff) {
      dropTime.value = diff.speed
    }
  }
}

// 自动下掉检查
function checkAutoFall() {
  if (!autoFallEnabled.value || gameOver.value || paused.value || preventAutoFall.value) return
  
  const fallDistance = findFallDistance(
    board.value,
    currentTetromino.value,
    currentX.value,
    currentY.value
  )
  
  // 只有在方块下方有较大悬空（距离大于2）且不在顶部时，才自动下掉
  if (fallDistance > 2 && currentY.value > 3) {
    currentY.value += Math.min(fallDistance - 2, 3) // 一次最多下降3格
  }
}

// 方块下落
function drop() {
  if (!moveTetromino(0, 1)) {
    // 方块不能继续下落，固定到游戏板上
    board.value = placeTetromino(
      board.value,
      currentTetromino.value,
      currentX.value,
      currentY.value
    )
    
    // 检查是否可以消行
    const result = clearLines(board.value)
    board.value = result.board
    
    if (result.linesCleared > 0) {
      lines.value += result.linesCleared
      score.value += result.linesCleared * 100 * level.value
      
      // 每消除10行提升一个等级
      if (lines.value >= level.value * 10) {
        level.value++
        // 不再自动调整速度，因为现在由难度决定
      }
    }
    
    // 生成新方块
    currentTetromino.value = nextTetromino.value
    nextTetromino.value = getRandomTetromino()
    currentX.value = Math.floor(BOARD_WIDTH / 2) - 1
    currentY.value = 0
    
    // 新方块生成后给予缓冲时间，防止立即下掉
    preventAutoFall.value = true
    setTimeout(() => {
      preventAutoFall.value = false
    }, 1000) // 1秒后才允许自动下掉
    
    // 检查游戏是否结束
    if (!isValidMove(board.value, currentTetromino.value, currentX.value, currentY.value)) {
      gameOver.value = true
      stopGameLoop()
      stopAutoFallLoop()
    }
  }
}

// 键盘事件处理
function handleKeyPress(event) {
  switch (event.code) {
    case 'ArrowLeft':
      moveTetromino(-1, 0)
      break
    case 'ArrowRight':
      moveTetromino(1, 0)
      break
    case 'ArrowDown':
      drop()
      break
    case 'ArrowUp':
      rotate()
      break
    case 'Space':
      event.preventDefault()
      togglePause()
      break
  }
}

// 移动端触摸事件处理
function handleTouchStart(event) {
  event.preventDefault()
  const touch = event.touches[0]
  touchState.startX = touch.clientX
  touchState.startY = touch.clientY
  touchState.startTime = Date.now()
  touchState.isMoving = false
}

function handleTouchMove(event) {
  event.preventDefault()
  touchState.isMoving = true
}

function handleTouchEnd(event) {
  event.preventDefault()
  if (gameOver.value || paused.value) return
  
  const touch = event.changedTouches[0]
  const endX = touch.clientX
  const endY = touch.clientY
  const endTime = Date.now()
  
  const deltaX = endX - touchState.startX
  const deltaY = endY - touchState.startY
  const deltaTime = endTime - touchState.startTime
  
  // 判断是否为点击操作（用于旋转）
  if (!touchState.isMoving && deltaTime < touchState.tapThreshold) {
    rotate()
    return
  }
  
  // 判断滑动方向
  if (Math.abs(deltaX) > Math.abs(deltaY)) {
    // 水平滑动
    if (Math.abs(deltaX) > touchState.threshold) {
      if (deltaX > 0) {
        moveTetromino(1, 0) // 向右
      } else {
        moveTetromino(-1, 0) // 向左
      }
    }
  } else {
    // 垂直滑动
    if (Math.abs(deltaY) > touchState.threshold) {
      if (deltaY > 0) {
        drop() // 向下滑动，快速下落
      }
    }
  }
}

function handleBoardClick() {
  // 点击游戏板旋转（仅在没有触摸事件时）
  if (!('ontouchstart' in window)) {
    rotate()
  }
}

// 暂停/继续游戏
function togglePause() {
  if (gameOver.value) {
    restartGame()
  } else {
    paused.value = !paused.value
    if (paused.value) {
      stopGameLoop()
      stopAutoFallLoop()
    } else {
      startGameLoop()
      startAutoFallLoop()
    }
  }
}

// 开始游戏循环
function startGameLoop() {
  if (gameLoop) clearInterval(gameLoop)
  
  gameLoop = setInterval(() => {
    if (!paused.value && !gameOver.value) {
      drop()
    }
  }, dropTime.value)
}

// 停止游戏循环
function stopGameLoop() {
  if (gameLoop) {
    clearInterval(gameLoop)
    gameLoop = null
  }
}

// 开始自动下掉循环
function startAutoFallLoop() {
  if (autoFallLoop) clearInterval(autoFallLoop)
  
  autoFallLoop = setInterval(() => {
    if (!paused.value && !gameOver.value && autoFallEnabled.value) {
      checkAutoFall()
    }
  }, 300) // 每300ms检查一次（降低频率）
}

// 停止自动下掉循环
function stopAutoFallLoop() {
  if (autoFallLoop) {
    clearInterval(autoFallLoop)
    autoFallLoop = null
  }
}

// 重新开始游戏
function restartGame() {
  board.value = createBoard()
  currentTetromino.value = getRandomTetromino()
  nextTetromino.value = getRandomTetromino()
  currentX.value = Math.floor(BOARD_WIDTH / 2) - 1
  currentY.value = 0
  score.value = 0
  level.value = 1
  lines.value = 0
  gameOver.value = false
  paused.value = false
  
  // 重置自动下掉防护
  preventAutoFall.value = true
  setTimeout(() => {
    preventAutoFall.value = false
  }, 1000) // 1秒后才允许自动下掉
  
  // 根据当前难度设置速度
  const diff = difficulties.value.find(d => d.level === difficulty.value)
  dropTime.value = diff ? diff.speed : 2000
  
  startGameLoop()
  startAutoFallLoop()
}

// 组件挂载时初始化
onMounted(() => {
  window.addEventListener('keydown', handleKeyPress)
  // 初始化难度速度
  const diff = difficulties.value.find(d => d.level === difficulty.value)
  dropTime.value = diff ? diff.speed : 2000
  
  startGameLoop()
  startAutoFallLoop()
})

// 组件卸载时清理
onUnmounted(() => {
  window.removeEventListener('keydown', handleKeyPress)
  stopGameLoop()
  stopAutoFallLoop()
})
</script>

<style scoped>
.tetris-game {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;
  padding: 20px;
}

.game-container {
  display: flex;
  gap: 30px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 15px;
  padding: 30px;
  backdrop-filter: blur(10px);
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
  position: relative;
}

/* 移动端顶部信息栏 */
.mobile-header {
  display: none;
  justify-content: space-between;
  align-items: center;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 10px 15px;
  margin-bottom: 15px;
  color: white;
  font-size: 14px;
  flex-wrap: wrap;
  gap: 10px;
}

.mobile-difficulty {
  display: none;
  align-items: center;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 10px 15px;
  margin-bottom: 15px;
  color: white;
  font-size: 14px;
  gap: 10px;
}

.difficulty-label {
  font-weight: bold;
  white-space: nowrap;
}

.mobile-difficulty-buttons {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.mobile-diff-btn {
  background: linear-gradient(45deg, #34495e, #2c3e50);
  color: white;
  border: none;
  padding: 6px 10px;
  border-radius: 6px;
  font-size: 11px;
  cursor: pointer;
  transition: all 0.3s ease;
  font-weight: bold;
  white-space: nowrap;
}

.mobile-diff-btn:hover {
  background: linear-gradient(45deg, #3498db, #2980b9);
}

.mobile-diff-btn.active {
  background: linear-gradient(45deg, #e74c3c, #c0392b);
  box-shadow: 0 0 8px rgba(231, 76, 60, 0.5);
}

.pause-btn-mobile {
  background: linear-gradient(45deg, #e74c3c, #c0392b);
  color: white;
  border: none;
  padding: 8px 16px;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
  white-space: nowrap;
}

.pause-btn-mobile:hover {
  background: linear-gradient(45deg, #c0392b, #a93226);
  transform: translateY(-1px);
}

/* 桌面端的侧边栏 */
.game-info {
  width: 200px;
  color: white;
}

.game-info h1 {
  font-size: 24px;
  margin-bottom: 20px;
  text-align: center;
  color: #fff;
  text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.5);
}

.score-info {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 15px;
  margin-bottom: 20px;
}

.score-info > div {
  margin-bottom: 8px;
  font-size: 16px;
  font-weight: bold;
}

.next-piece {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 15px;
  margin-bottom: 20px;
}

.next-piece h3 {
  margin-bottom: 10px;
  color: #fff;
}

.next-preview {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.preview-row {
  display: flex;
  gap: 2px;
}

.preview-cell {
  width: 20px;
  height: 20px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 2px;
}

.controls {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 15px;
}

.difficulty-settings {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 15px;
  margin-bottom: 20px;
}

.difficulty-settings h3 {
  margin-bottom: 10px;
  color: #fff;
}

.difficulty-buttons {
  display: grid;
  grid-template-columns: 1fr 1fr 1fr;
  gap: 6px;
  margin-bottom: 10px;
}

.difficulty-btn {
  background: linear-gradient(45deg, #34495e, #2c3e50);
  color: white;
  border: none;
  padding: 8px 12px;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
  font-weight: bold;
}

.difficulty-btn:hover {
  background: linear-gradient(45deg, #3498db, #2980b9);
  transform: translateY(-1px);
}

.difficulty-btn.active {
  background: linear-gradient(45deg, #e74c3c, #c0392b);
  box-shadow: 0 0 10px rgba(231, 76, 60, 0.5);
}

.difficulty-info {
  margin-top: 8px;
}

.difficulty-desc {
  font-size: 11px;
  color: #bbb;
  line-height: 1.3;
}

.controls h3 {
  margin-bottom: 10px;
  color: #fff;
}

.control-item {
  margin-bottom: 5px;
  font-size: 14px;
  color: #ccc;
}

/* 游戏板 */
.game-board {
  position: relative;
  display: flex;
  flex-direction: column;
  border: 3px solid rgba(255, 255, 255, 0.8);
  border-radius: 10px;
  background: linear-gradient(135deg, rgba(20, 30, 48, 0.95), rgba(36, 59, 85, 0.95));
  overflow: hidden;
  touch-action: none; /* 禁止默认触摸行为 */
  user-select: none; /* 禁止文本选择 */
  box-shadow: 
    0 0 20px rgba(52, 152, 219, 0.3),
    inset 0 0 20px rgba(255, 255, 255, 0.1),
    0 8px 32px rgba(0, 0, 0, 0.3);
  backdrop-filter: blur(5px);
  animation: boardGlow 3s ease-in-out infinite alternate;
  width: 300px; /* 10列 × 30px */
  height: 600px; /* 20行 × 30px */
}

@keyframes boardGlow {
  0% {
    box-shadow: 
      0 0 20px rgba(52, 152, 219, 0.3),
      inset 0 0 20px rgba(255, 255, 255, 0.1),
      0 8px 32px rgba(0, 0, 0, 0.3);
  }
  100% {
    box-shadow: 
      0 0 25px rgba(52, 152, 219, 0.5),
      inset 0 0 25px rgba(255, 255, 255, 0.15),
      0 10px 40px rgba(0, 0, 0, 0.4);
  }
}

.board-row {
  display: flex;
  height: 30px; /* 固定行高 */
}

.board-cell {
  width: 30px;
  height: 30px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  background: 
    linear-gradient(135deg, 
      rgba(255, 255, 255, 0.1) 0%, 
      rgba(255, 255, 255, 0.05) 50%,
      rgba(0, 0, 0, 0.1) 100%);
  transition: all 0.2s ease;
  position: relative;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.1);
  box-sizing: border-box;
  margin: 0;
  padding: 0;
  flex-shrink: 0;
}

.board-cell::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(45deg, 
    rgba(255, 255, 255, 0.15) 0%, 
    transparent 50%, 
    rgba(255, 255, 255, 0.08) 100%);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.board-cell:hover::before {
  opacity: 1;
}

/* 移动端虚拟控制按钮 */
.mobile-controls {
  display: none;
  flex-direction: column;
  gap: 15px;
  margin-top: 20px;
  width: 100%;
}

.control-row {
  display: flex;
  justify-content: center;
  gap: 20px;
}

.control-btn {
  background: linear-gradient(45deg, #3498db, #2980b9);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 15px 20px;
  font-size: 16px;
  font-weight: bold;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(52, 152, 219, 0.3);
  touch-action: manipulation;
  user-select: none;
  min-width: 80px;
  min-height: 50px;
}

.control-btn:active {
  transform: translateY(2px);
  box-shadow: 0 2px 8px rgba(52, 152, 219, 0.4);
}

.move-btn {
  background: linear-gradient(45deg, #27ae60, #2ecc71);
  box-shadow: 0 4px 15px rgba(39, 174, 96, 0.3);
}

.rotate-btn {
  background: linear-gradient(45deg, #e67e22, #f39c12);
  box-shadow: 0 4px 15px rgba(230, 126, 34, 0.3);
}

.drop-btn {
  background: linear-gradient(45deg, #e74c3c, #c0392b);
  box-shadow: 0 4px 15px rgba(231, 76, 60, 0.3);
  flex: 1;
}

.pause-btn {
  background: linear-gradient(45deg, #9b59b6, #8e44ad);
  box-shadow: 0 4px 15px rgba(155, 89, 182, 0.3);
  flex: 1;
}

/* 游戏结束和暂停界面 */
.game-over, .paused {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.8);
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
}

.game-over-content, .paused-content {
  text-align: center;
  background: rgba(255, 255, 255, 0.1);
  padding: 30px;
  border-radius: 15px;
  backdrop-filter: blur(10px);
}

.game-over-content h2, .paused-content h2 {
  margin-bottom: 15px;
  font-size: 28px;
  color: #fff;
}

.game-over-content p {
  margin-bottom: 20px;
  font-size: 18px;
  color: #ccc;
}

.restart-button {
  background: linear-gradient(45deg, #3498db, #2980b9);
  color: white;
  border: none;
  padding: 12px 24px;
  border-radius: 8px;
  font-size: 16px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.restart-button:hover {
  background: linear-gradient(45deg, #2980b9, #1f5f8b);
  transform: translateY(-2px);
  box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
}

/* 移动端适配 */
@media screen and (max-width: 768px) {
  .tetris-game {
    padding: 10px;
    align-items: flex-start;
  }
  
  .game-container {
    flex-direction: column;
    gap: 15px;
    padding: 15px;
    width: 100%;
    max-width: 100vw;
    margin: 0;
  }
  
  .mobile-header,
  .mobile-difficulty {
    display: flex;
  }
  
  .game-info {
    display: none; /* 移动端隐藏侧边栏 */
  }
  
  .game-board {
    align-self: center;
    border-width: 2px;
    box-shadow: 
      0 0 15px rgba(52, 152, 219, 0.4),
      inset 0 0 15px rgba(255, 255, 255, 0.1),
      0 6px 24px rgba(0, 0, 0, 0.3);
    width: 250px; /* 10列 × 25px */
    height: 500px; /* 20行 × 25px */
  }
  
  .board-row {
    height: 25px; /* 移动端行高 */
  }
  
  .board-cell {
    width: 25px;
    height: 25px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    box-sizing: border-box;
    margin: 0;
    padding: 0;
    flex-shrink: 0;
  }
  
  .preview-cell {
    width: 15px;
    height: 15px;
  }
  
  .mobile-controls {
    display: flex;
  }
  
  .control-item.desktop-only {
    display: none;
  }
  
  .control-item.mobile-only {
    display: block;
  }
  
  .game-over-content, .paused-content {
    padding: 20px;
    margin: 0 10px;
  }
  
  .game-over-content h2, .paused-content h2 {
    font-size: 24px;
  }
}

@media screen and (max-width: 480px) {
  .game-board {
    width: 200px; /* 10列 × 20px */
    height: 400px; /* 20行 × 20px */
  }
  
  .board-row {
    height: 20px; /* 小屏幕行高 */
  }
  
  .board-cell {
    width: 20px;
    height: 20px;
    border: 1px solid rgba(255, 255, 255, 0.12);
    box-sizing: border-box;
    margin: 0;
    padding: 0;
    flex-shrink: 0;
  }
  
  .control-btn {
    padding: 12px 16px;
    font-size: 14px;
    min-width: 70px;
    min-height: 45px;
  }
  
  .mobile-header {
    font-size: 12px;
    padding: 8px 12px;
  }
  
  .pause-btn-mobile {
    padding: 6px 12px;
    font-size: 11px;
  }
}

/* 桌面端隐藏移动端元素 */
@media screen and (min-width: 769px) {
  .mobile-header,
  .mobile-controls {
    display: none;
  }
  
  .control-item.mobile-only {
    display: none;
  }
  
  .control-item.desktop-only {
    display: block;
  }
}

/* 横屏手机适配 */
@media screen and (max-height: 600px) and (orientation: landscape) {
  .game-container {
    flex-direction: row;
    gap: 20px;
  }
  
  .mobile-controls {
    margin-top: 0;
    margin-left: 20px;
    width: auto;
    min-width: 200px;
  }
  
  .board-cell {
    width: 18px;
    height: 18px;
  }
  
  .control-btn {
    padding: 10px 14px;
    font-size: 13px;
    min-width: 60px;
    min-height: 40px;
  }
}
</style>