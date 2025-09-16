# 心情窃贼 (Mood Thief) Demo

A 2D stealth game demo where you manipulate NPC emotions to navigate through levels.

## How to Play

### Controls
- **WASD** or **Arrow Keys**: Move player
- **E**: Copy emotion from nearby NPC
- **R**: Release copied emotion to nearby NPC  
- **Space**: Hide behind green hiding spots

### Game Mechanics

1. **Emotion System**: NPCs have different emotions that affect their behavior:
   - **Angry (Red NPC)**: Chases player faster when detected
   - **Sleepy (Yellow NPC)**: Moves slowly, easier to avoid
   - **Curious (Purple NPC)**: Investigates disturbances

2. **Stealth**: 
   - NPCs will chase you if they see you
   - Hide behind green blocks to become invisible
   - Use walls and timing to avoid detection

3. **Emotion Manipulation**:
   - Get close to an NPC and press **E** to copy their emotion
   - Get close to another NPC and press **R** to give them the copied emotion
   - Each NPC can have up to 2 emotions at once
   - Use this to make aggressive NPCs sleepy or curious NPCs angry

### Demo Setup
- Simple room with walls
- 3 NPCs with different starting emotions
- 2 hiding spots (green blocks)
- Player character (blue)

### Running the Demo
1. Open the project in Godot 4.4
2. Press F5 to run the game
3. The main scene is `map.tscn`

## Files Structure
- `Player.gd`: Player character controller
- `NPC.gd`: NPC behavior and emotion system
- `GameSetup.gd`: Initial game state setup
- `UI.gd`: User interface and controls display
- `map.tscn`: Main game scene
- `project.godot`: Godot project configuration
