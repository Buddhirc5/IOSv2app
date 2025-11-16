# How to Run WriterMood App

## ✅ Quick Steps

### 1. Clean Everything (Important!)
In Xcode menu bar:
- **Product → Clean Build Folder** (⌘⇧K)
- Wait for "Clean Finished"

### 2. Quit and Restart Simulator
- **Simulator → Quit Simulator** (⌘Q)
- Close Xcode completely
- Reopen Xcode
- Open the project

### 3. Run the App
- Press **⌘R** or click the Play button ▶️
- Wait 30-60 seconds for first launch
- The simulator will open and launch WriterMood

### 4. Enable Keyboard in Simulator
Once the app is running:
- In Simulator menu: **I/O → Keyboard → Connect Hardware Keyboard** (⌘K)
- Or: **I/O → Keyboard → Toggle Software Keyboard** (⌘K)

### 5. Test the App
1. Tap the **+ button** (bottom right)
2. The keyboard should appear automatically
3. Type: "I feel calm and peaceful today"
4. Watch the mood change to "Calm" with blue colors!
5. Tap **Save**

---

## 🐛 Troubleshooting

### Problem: App times out on launch
**Solution:**
1. Quit Simulator completely (⌘Q)
2. In Xcode: Product → Clean Build Folder (⌘⇧K)
3. Close Xcode
4. Delete DerivedData:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData/IOSv2app-*
   ```
5. Reopen Xcode and try again

### Problem: Keyboard doesn't show
**Solution:**
- In Simulator: I/O → Keyboard → Toggle Software Keyboard (⌘K)
- Or: Use your Mac's hardware keyboard to type directly

### Problem: Preview shows "No Selection"
**Solution:**
- Don't use Preview mode, use actual simulator
- Press ⌘R to run on simulator instead

### Problem: Build succeeds but app doesn't launch
**Solution:**
1. Select a different simulator (iPhone 15 instead of 16)
2. Try: Product → Run Without Building (⌘⌃R)
3. Reset simulator: Simulator → Device → Erase All Content and Settings

---

## ✨ What You Should See

### Home Screen:
- "WriterMood" title at top
- Empty state with pencil icon
- "No Notes Yet" message
- Glowing + button (bottom right)
- Menu button (top right)

### When You Tap +:
- Note editor opens
- Keyboard appears automatically
- Title field at top
- Large text area below
- Mood indicator bar at bottom

### When You Type:
- Mood updates in real-time
- Colors change smoothly
- Word count updates
- UI adapts to your mood!

---

## 🎯 First Test

Try typing these to test mood detection:

**Calm:**
```
I feel so peaceful and serene today. 
Everything is calm and tranquil.
```

**Happy:**
```
I'm so happy and cheerful! 
Today is wonderful and bright.
```

**Inspired:**
```
I have such creative ideas flowing! 
This innovation is brilliant.
```

---

## ⌨️ Keyboard Shortcuts in Simulator

- **⌘K** - Toggle keyboard
- **⌘⇧H** - Home button
- **⌘R** - Rotate device
- **⌘1** - 100% scale
- **⌘2** - 75% scale
- **⌘3** - 50% scale

---

## 💡 Pro Tips

1. **First launch is slow** - Subsequent launches are faster
2. **Use hardware keyboard** - Faster than on-screen keyboard
3. **Test on different devices** - Try iPhone 15, 14, etc.
4. **Clear cache if issues** - Clean build folder helps

---

Good luck! Your WriterMood app should now launch perfectly! 🎉
