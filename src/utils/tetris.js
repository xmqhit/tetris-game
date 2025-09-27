// 定义7种俄罗斯方块形状
export const TETROMINOS = {
  I: {
    shape: [
      [0, 0, 0, 0],
      [1, 1, 1, 1],
      [0, 0, 0, 0],
      [0, 0, 0, 0]
    ],
    color: '#00f0f0'
  },
  O: {
    shape: [
      [1, 1],
      [1, 1]
    ],
    color: '#f0f000'
  },
  T: {
    shape: [
      [0, 1, 0],
      [1, 1, 1],
      [0, 0, 0]
    ],
    color: '#a000f0'
  },
  S: {
    shape: [
      [0, 1, 1],
      [1, 1, 0],
      [0, 0, 0]
    ],
    color: '#00f000'
  },
  Z: {
    shape: [
      [1, 1, 0],
      [0, 1, 1],
      [0, 0, 0]
    ],
    color: '#f00000'
  },
  J: {
    shape: [
      [1, 0, 0],
      [1, 1, 1],
      [0, 0, 0]
    ],
    color: '#0000f0'
  },
  L: {
    shape: [
      [0, 0, 1],
      [1, 1, 1],
      [0, 0, 0]
    ],
    color: '#f0a000'
  }
}

// 游戏配置常量
export const BOARD_WIDTH = 10
export const BOARD_HEIGHT = 20
export const CELL_SIZE = 30

// 创建空的游戏板
export function createBoard() {
  return Array(BOARD_HEIGHT).fill().map(() => Array(BOARD_WIDTH).fill(0))
}

// 随机获取一个方块
export function getRandomTetromino() {
  const tetrominoKeys = Object.keys(TETROMINOS)
  const randomKey = tetrominoKeys[Math.floor(Math.random() * tetrominoKeys.length)]
  return {
    ...TETROMINOS[randomKey],
    type: randomKey
  }
}

// 旋转方块矩阵
export function rotateTetromino(matrix) {
  const rotated = matrix[0].map((_, index) =>
    matrix.map(row => row[index]).reverse()
  )
  return rotated
}

// 检查方块是否可以放置在指定位置
export function isValidMove(board, tetromino, x, y) {
  for (let row = 0; row < tetromino.shape.length; row++) {
    for (let col = 0; col < tetromino.shape[row].length; col++) {
      if (tetromino.shape[row][col]) {
        const newX = x + col
        const newY = y + row
        
        // 检查边界
        if (newX < 0 || newX >= BOARD_WIDTH || newY >= BOARD_HEIGHT) {
          return false
        }
        
        // 检查是否与已存在的方块冲突
        if (newY >= 0 && board[newY][newX]) {
          return false
        }
      }
    }
  }
  return true
}

// 将方块放置到游戏板上
export function placeTetromino(board, tetromino, x, y) {
  const newBoard = board.map(row => [...row])
  
  for (let row = 0; row < tetromino.shape.length; row++) {
    for (let col = 0; col < tetromino.shape[row].length; col++) {
      if (tetromino.shape[row][col]) {
        const newX = x + col
        const newY = y + row
        if (newY >= 0) {
          newBoard[newY][newX] = tetromino.color
        }
      }
    }
  }
  
  return newBoard
}

// 检查并清除满行
export function clearLines(board) {
  let linesCleared = 0
  const newBoard = []
  
  for (let row = 0; row < board.length; row++) {
    if (board[row].every(cell => cell !== 0)) {
      linesCleared++
    } else {
      newBoard.push([...board[row]])
    }
  }
  
  // 在顶部添加空行
  while (newBoard.length < BOARD_HEIGHT) {
    newBoard.unshift(Array(BOARD_WIDTH).fill(0))
  }
  
  return { board: newBoard, linesCleared }
}

// 计算方块可以下降的距离（用于自动下掉功能）
export function findFallDistance(board, tetromino, x, y) {
  let distance = 0
  let testY = y
  
  // 从当前位置开始，逐行向下检测
  while (isValidMove(board, tetromino, x, testY + 1)) {
    testY++
    distance++
  }
  
  return distance
}