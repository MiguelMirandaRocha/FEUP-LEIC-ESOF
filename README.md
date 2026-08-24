# SmartByte

<p align="center">
  <img src="PitchImage.png" width="600"/>
</p>

![Project Grade](https://img.shields.io/badge/Project_Grade-18.5%2F20-1E90FF?style=for-the-badge&labelColor=21262d)
![Course](https://img.shields.io/badge/Course-ESOF-1E90FF?style=for-the-badge&labelColor=21262d)
![Course Grade](https://img.shields.io/badge/Course_Grade-18%2F20-1E90FF?style=for-the-badge&labelColor=21262d)
![Year](https://img.shields.io/badge/Year-2025%2F26-1E90FF?style=for-the-badge&labelColor=21262d)

## Project Description

SmartByte is a Flutter mobile app that helps users avoid food waste: scan a barcode to add items to a digital pantry, get notified before things expire, and receive recipe suggestions built around what's about to go bad. It runs client-side against Firebase (auth, Firestore, storage) and integrates with Open Food Facts for barcode lookups and a recipes database for suggestions.

This was a 5-person team project (Dalton Djoesman, Gustavo Bastos, Isaac Santos, Miguel Lopes and myself) for the Engenharia de Software (ESOF) course unit, FEUP, 2025/26, developed iteratively across a Sprint 0 prototype and three graded sprints.

The full software development report — product vision, requirements/survey validation, domain model, architecture, sprint-by-sprint retrospectives and boards, AI tool usage log, and the project pitch — is kept intact as delivered to the teacher, in [`Delivered_Readme.md`](./Delivered_Readme.md), since it already follows the course's required reporting structure.

A full archive of every issue and pull request from the original repository (author, timestamps, labels, reviewers, commits, merge info) is kept in [`Issue_PR_Archive.md`](./Issue_PR_Archive.md) for individual-contribution tracking.

> This repository is a personal mirror (with full commit history preserved) of the original group submission on the FEUP org repo.

## My Contribution

My role in this project ended up being more based on the Project Manager role, as I mostly took care of the authoring of issues. This was due to personal interest in this core area of software development, and discussed previously with the team. I authored most of the Epics and User Stories, and focused most of my time into creating atomic issues that could quickly be completed by the team. 

On top of that, I also worked on the Calendar prototype, Sprint documentation, and was responsible for delivering the final pitch to the class (~200 people). 

## Development Environment

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- A simulator/emulator or physical device

### Setup

```bash
cd smart_byte
flutter pub get
flutter run
```
