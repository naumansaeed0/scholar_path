# 🎓 Scholar Path  

A multi-tiered, intelligent educational ecosystem built with Flutter. Designed to empower students, educators, and institutions through AI-driven insights, real-time collaboration, and a privacy-conscious data architecture.

---

## ✨ Features  

### 👤 Multi-Role System  
- **Admin:** Manage classes, semesters, teachers, and students  
- **Teacher:** Create quizzes, upload materials, track performance  
- **Student:** Personalized dashboard, study planner, and learning resources  

### 🧠 AI-Powered Learning  
- Automatic quiz generation using Google Generative AI (Gemini)  
- Helps educators create structured assessments instantly  

### ☁️ Cloud & Sync  
- Firebase Authentication & Firestore for real-time data  
- Seamless synchronization across devices  

### 📂 Smart File Management  
- Google Drive integration for secure material storage  
- Local file picker support for uploads  

### 📊 Performance Analytics  
- Interactive charts using FL Chart  
- Track progress, scores, and trends visually  

### 🔄 Offline-First Experience  
- Hive local database for caching  
- Works even with limited connectivity  

### 🎨 Modern UI/UX  
- Clean, responsive Flutter interface  
- Designed for productivity and clarity  

---

## 🏗️ Architecture  

This project follows a **Service–Repository Pattern** with a modular structure:
```
lib/
├── core/ # Themes, constants, routing (AutoRoute)
├── flows/ # Feature-based UI modules (Admin, Teacher, Student, Auth)
├── models/ # Data models + Hive adapters
├── repositories/ # Data abstraction layer (Firebase & Hive)
├── services/ # Business logic layer
└── widgets/ # Reusable UI components
```



### Why this architecture?  

- **Separation of Concerns:** UI, logic, and data layers are independent  
- **Scalability:** Easy to add new features  
- **Maintainability:** Cleaner debugging and updates  
- **Testability:** Logic can be tested independently  

---

## 🛠️ Technology Stack  

- **Framework:** Flutter (^3.5.3)  
- **State Management:** Provider  
- **Navigation:** AutoRoute (Type-safe routing)  
- **Backend:** Firebase (Auth + Firestore)  
- **Local Database:** Hive  
- **AI Integration:** Google Generative AI (Gemini API)  
- **Charts:** FL Chart  

---

## 🧠 AI System Overview  

- **Input:** Study material / prompts from teachers  
- **Processing:** Gemini API generates MCQs  
- **Storage:** Saved in Firebase Firestore  
- **Output:** Instantly available to students  

---

## 🚀 Getting Started  

### Prerequisites  

- Flutter SDK (^3.5.3)  
- Firebase project setup  
- Gemini API key  

---

### Installation  

#### 1. Clone the repository  
```bash
git clone https://github.com/your-username/scholar_path.git
cd scholar_path
```


---

## 📝 Key Concepts Explained  

### 🔐 Hybrid Data Strategy  
- **Firebase:** Real-time data (users, quizzes, notifications)  
- **Google Drive:** File storage (notes, videos, PDFs)  
- **Hive:** Local caching for offline usage  

### 📊 Performance Tracking  
- Visual charts for student progress  
- Helps identify weak areas  
- Enables better decision-making for teachers  

### 📱 Multi-Role Experience  
- **Admin:** System control  
- **Teacher:** Content + analytics  
- **Student:** Learning + planning  

---

## 🤝 Contributing   

```
Fork the repository
Create a feature branch (git checkout -b feature/feature-name)
Commit changes (git commit -m "Add feature")
Push to GitHub (git push origin feature/feature-name)
Open a Pull Request
```

---

## ❤️ Final Note
Built to simplify education through technology, intelligence, and accessibility.
