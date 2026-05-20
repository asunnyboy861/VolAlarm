# Git Repositories

## Main App (iOS Application)

| Item | Value |
|------|-------|
| **Repository Name** | VolAlarm |
| **Git URL** | git@github.com:asunnyboy861/VolAlarm.git |
| **Repo URL** | https://github.com/asunnyboy861/VolAlarm |
| **Visibility** | Public |
| **Primary Language** | Swift |
| **GitHub Pages** | ✅ **ENABLED** (from `/docs` folder) |

## Policy Pages (Deployed from Main Repository /docs)

| Page | URL | Status |
|------|-----|--------|
| Landing Page | https://asunnyboy861.github.io/VolAlarm/ | ✅ Active |
| Support | https://asunnyboy861.github.io/VolAlarm/support.html | ✅ Active |
| Privacy Policy | https://asunnyboy861.github.io/VolAlarm/privacy.html | ✅ Active |

## Repository Structure

```
VolAlarm/
├── VolAlarm/                       # iOS App Source Code
│   ├── VolAlarm.xcodeproj/         # Xcode Project
│   ├── VolAlarm/                   # Swift Source Files
│   │   ├── Views/
│   │   ├── Models/
│   │   ├── ViewModels/
│   │   └── Services/
│   └── ...
├── docs/                           # Policy Pages (GitHub Pages source)
│   ├── index.html
│   ├── support.html
│   ├── privacy.html
│   └── terms.html
├── .github/workflows/
│   └── deploy.yml
├── us.md
├── keytext.md
├── capabilities.md
├── icon.md
├── price.md
└── nowgit.md
```
