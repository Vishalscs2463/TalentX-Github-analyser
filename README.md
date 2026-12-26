# TalentX — GitHub Talent Analyzer

An AI-powered developer intelligence platform that analyzes any public GitHub profile and generates a **Talent Score**, **Skill Level classification**, **achievement badges**, **feature contribution chart**, and **Explainable AI (SHAP)** insights.

---

## Features

- **Talent Score (0–100):** Weighted, normalized score based on commits, public repositories, stars, and language diversity.
- **ML Skill Classification:** Uses a pre-trained Random Forest model (`trained_model.pkl`) with a rule-based fallback (`Beginner`, `Intermediate`, `Advanced`, `Expert`).
- **Explainable AI (XAI):** Generates human-readable explanations for each feature's impact using **SHAP** (`TreeExplainer`), falling back to weighted `feature_importances_` when needed.
- **Interactive Dashboard:**
  - **Score Card** & **Skill Card** with profile metadata
  - **Achievement Badges** (10 badges across Gold, Silver, Bronze, Elite, and Rare tiers — e.g., *Polyglot*, *Commit King*, *Star Power*, *Expert Dev*, *Well Rounded*)
  - **Feature Contributions Bar Chart** (built with Recharts)
  - **Top Languages Pills** & **Developer Strengths List**
- **Mock Data Mode:** Built-in toggle in the UI to test and demo the dashboard without hitting the backend or GitHub API rate limits.
- **Interactive API Docs:** Auto-generated Swagger UI via FastAPI at `/docs`.

---

## Tech Stack

| Layer | Technologies |
|---|---|
| **Frontend** | React 18, Vite 5, Recharts, CSS Modules |
| **Backend** | FastAPI, Uvicorn, Pydantic, Requests |
| **ML & XAI** | scikit-learn (Random Forest), NumPy, Joblib, SHAP |
| **Testing** | Pytest, HTTPX / FastAPI TestClient |
| **External API** | GitHub REST API v3 |

---

## Project Structure

```text
TalentX-Github-analyser-main/
├── backend/
│   ├── app/
│   │   └── xai/
│   │       └── explainer.py      # SHAP & feature-importance explanation engine
│   ├── main.py                   # FastAPI server, GitHub fetcher, /analyze endpoint
│   ├── score_calculator.py       # Weighted talent score, skill level & strengths logic
│   ├── trained_model.pkl         # Pre-trained Random Forest classifier
│   ├── requirements.txt          # Python dependencies
│   ├── test_api.py               # FastAPI endpoint tests
│   └── README_MEMBER2.md         # Backend integration notes
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   │   ├── AchievementBadges.jsx
│   │   │   ├── ContributionsChart.jsx
│   │   │   ├── LanguagePills.jsx
│   │   │   ├── ScoreCard.jsx
│   │   │   ├── SkillCard.jsx
│   │   │   └── StrengthsList.jsx
│   │   ├── data/
│   │   │   └── mockData.js       # Sample profiles for Mock data mode
│   │   ├── App.jsx               # Main dashboard & API integration
│   │   ├── index.css
│   │   └── main.jsx
│   ├── index.html
│   ├── package.json
│   └── vite.config.js
├── tests/
│   ├── test_api.py               # Extended API tests
│   └── test_model.py             # Unit tests for scoring, model & explainer
├── .gitignore
└── README.md
```

---

## How It Works

```mermaid
flowchart LR
    U["User enters GitHub username"] --> FE["React + Vite Frontend<br/>(localhost:5173)"]
    FE -- "POST /analyze" --> API["FastAPI Backend<br/>(localhost:8000)"]
    API --> GH["GitHub REST API v3"]
    GH --> SC["score_calculator.py<br/>Talent Score & Strengths"]
    GH --> ML["trained_model.pkl<br/>Skill Classification"]
    GH --> XAI["explainer.py<br/>SHAP Explanations"]
    SC & ML & XAI --> API
    API -- "JSON response" --> FE
```

### Talent Score Formula

The score is calculated in `backend/score_calculator.py` using normalized caps:

```text
Talent Score = (
    0.30 * min(commits / 500, 1.0) +
    0.20 * min(repos / 50, 1.0) +
    0.20 * min(stars / 200, 1.0) +
    0.30 * min(languages_count / 10, 1.0)
) * 100
```

### Rule-Based Skill Level Fallback

If `trained_model.pkl` is unavailable, skill levels fall back to:

| Score Range | Skill Level |
|---|---|
| `>= 75` | Expert |
| `50 – 74.99` | Advanced |
| `25 – 49.99` | Intermediate |
| `< 25` | Beginner |

> **Note on commits:** Commit activity is estimated from recent public `PushEvent` entries via GitHub's public events endpoint (with a follower-based fallback of `min(followers * 2, 500)` if no recent push events are returned).

---

## Prerequisites

- **Python** 3.10+ (3.11 recommended)
- **Node.js** 18+ and **npm**
- *(Optional)* A **GitHub Personal Access Token** (no special scopes needed for public data) to avoid unauthenticated API rate limits.

---

## Setup & Running Locally

You need to run the **backend** and **frontend** in two separate terminals.

### 1. Backend Setup (FastAPI)

```bash
cd backend
```

Create and activate a virtual environment:

```bash
# Windows (PowerShell)
python -m venv venv
.\venv\Scripts\Activate.ps1

# macOS / Linux
python3 -m venv venv
source venv/bin/activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

*(Optional)* Set a GitHub token to increase API rate limits:

```powershell
# Windows (PowerShell)
$env:GITHUB_TOKEN = "your_github_token_here"
```

```bash
# macOS / Linux
export GITHUB_TOKEN="your_github_token_here"
```

Start the API server:

```bash
uvicorn main:app --port 8000 --reload
```

- API base URL: **http://localhost:8000**
- Interactive Swagger docs: **http://localhost:8000/docs**

### 2. Frontend Setup (React + Vite)

Open a **second terminal**:

```bash
cd frontend
npm install
npm run dev
```

*(On Windows PowerShell, if `npm.ps1` is blocked by execution policy, use `npm.cmd install` and `npm.cmd run dev`.)*

Open **http://localhost:5173/** in your browser.

---

## API Reference

### `GET /`
Health / welcome message.

**Response:**
```json
{
  "message": "GitHub Talent Analyzer API is running 🚀"
}
```

### `POST /analyze`
Fetches a GitHub user's public data, calculates their talent score, predicts their skill level, and generates SHAP-based explanations.

**Request Body:**
```json
{
  "username": "torvalds"
}
```

**Sample Response (`200 OK`):**
```json
{
  "username": "torvalds",
  "name": "Linus Torvalds",
  "avatar_url": "https://avatars.githubusercontent.com/...",
  "bio": "...",
  "location": "Portland, OR",
  "talent_score": 82.5,
  "skill_level": "Expert",
  "top_languages": ["C", "Python", "Shell"],
  "strengths": [
    "High commit activity — actively contributes code",
    "Community recognition — projects attract stars"
  ],
  "feature_contributions": {
    "commits": 30.0,
    "repos": 4.8,
    "stars": 20.0,
    "languages": 15.0
  },
  "explanation": [
    "High commit activity strongly boosted your score — ... (very high impact)"
  ],
  "raw_metrics": {
    "commits": 500,
    "repos": 12,
    "stars": 180000,
    "languages_count": 5,
    "followers": 200000
  }
}
```

**Error Responses:**
| Status | Meaning |
|---|---|
| `400` | Empty username |
| `404` | GitHub user not found |
| `429` | GitHub API rate limit exceeded |
| `502` | Failed to fetch data from GitHub API |

---

## Running Tests

```bash
# Model, scoring & explainer unit tests
pytest tests/test_model.py -v

# Backend API tests (run from backend/)
cd backend
pytest test_api.py -v
```

> Some API tests make live requests to GitHub and may hit rate limits without `GITHUB_TOKEN`. Note also that `backend/test_api.py` includes a test for `GET /health`, which is not currently implemented in `backend/main.py` (use `GET /` for status checks).

---

## Troubleshooting & Notes

- **Cannot reach backend at `localhost:8000`:** Ensure the FastAPI server is running inside the `backend/` directory (so it can find `trained_model.pkl`). If you only want to preview the UI, check the **Mock data** toggle on the page.
- **GitHub API rate limit hit (`429`):** Unauthenticated GitHub requests are limited to 60/hour per IP. Export `GITHUB_TOKEN` in your terminal before launching `uvicorn`, or switch on **Mock data** in the UI.
- **`scikit-learn` `InconsistentVersionWarning`:** `trained_model.pkl` was serialized with `scikit-learn 1.6.1`, while `backend/requirements.txt` pins `1.4.2`. The model loads and runs, though aligning the `scikit-learn` version or retraining is recommended for consistent behavior across environments.
- **Windows PowerShell `npm.ps1` execution policy error:** Run `npm.cmd run dev` instead of `npm run dev`.
- **Environment variables:** `backend/main.py` reads `GITHUB_TOKEN` from the process environment (`os.getenv`), so set it in your terminal session (a `.env` file is not automatically loaded without adding `load_dotenv()`).
