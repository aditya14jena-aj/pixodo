# ✅ TodoApp — Clean, Local, Pixel-Perfect

A **minimalist, offline-first** task manager built with Flutter , built from scratch manually.  
Designed for **speed, tactile feel, and a distinct retro-modern aesthetic** (Pixelify Sans + Yellow/Black/White).

> **No accounts. No cloud. No ads. Just your tasks.**

---

## ✨ Current Features

### 🎯 Core Task Management
- **Create** tasks via FAB → Bottom Sheet Dialog
- **Edit** existing tasks via **Left-Slide → Edit** (pre-fills name & status)
- **Delete** via **Right-Slide → Delete** (with confirmation dialog)
- **Toggle Completion** via Checkbox (instant strikethrough + haptic click)
- **Reorder** tasks via **Long-Press Drag & Drop** (persists order)

### 🧠 Smart UX Details
- **Separate Create vs Edit Flows**  
  - *Create*: Simple input, defaults to **Incomplete**  
  - *Edit*: Shows **Completion Toggle** so you can "unstrike" immediately
- **Keyboard "Done" = Save** — no thumb travel to button
- **Haptic Feedback** on every tap (checkbox, buttons, slide actions)
- **Empty State Illustration** with friendly copy when list is empty
- **Input Validation** — blocks empty/whitespace tasks

### 💾 Data & Persistence
- **Hive (NoSQL)** — lightning-fast local storage on device
- **Auto-save** on every change (create, edit, delete, reorder, toggle)
- **Survives app kill / phone restart / OS updates**

### 🎨 Aesthetic & Theme (Locked In)
| Element | Choice |
| :--- | :--- |
| **Font** | `GoogleFonts.pixelifySans` (Retro pixel vibe) |
| **Palette** | `Yellow[200]` BG · `Yellow[300]` Cards · `Black` Text · `White` Accents |
| **Shape** | Sharp `8px` radius tiles · `12px` slide buttons |
| **Material** | `useMaterial3: false` (Classic M2 buttons/dialogs) |
| **Slide Actions** | **Teal** (Edit) · **Red** (Delete) · `StretchMotion` |

---

## 🛠 Tech Stack

| Layer | Package / Tool |
| :--- | :--- |
| **Framework** | Flutter (Dart 3+) |
| **Local DB** | `hive_flutter` + `hive_generator` |
| **Slide UI** | `flutter_slidable` v3 |
| **Fonts** | `google_fonts` (Pixelify Sans) |
| **Architecture** | `ChangeNotifier` (Provider) — *ready to swap to Riverpod/Bloc* |
| **Haptics** | `flutter/services.dart` (SelectionClick, LightImpact) |

---
