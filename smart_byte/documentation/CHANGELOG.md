# Changelog

Most notable changes to SmartByte are documented in this file.

## 2026-04-22 -> Sprint 1 Delivery - Work

### Final Technologies tested
- Edamam MCP - After researching and testing the viability of this approach, the team decided to guide the development against the of this MCP.

### Added

- **Ingredient Database** — Base list of common ingredients with English
and Portuguese names and associated units (#65)
- **Adding Ingredients UI** - Designed the form / page needed to add ingredient to database (#66)
- **Expity Date Selector Improvements** - Developed the form with greyed out calendar if in the past, as well as warning if selected date in the past (#67)
- **Custom Ingredient** - If a user wishes to add a custom ingredient that was not in the base list, he can now add his own custom ingredients to the list (#68)
- **Database API connetion** - Developed the required functionality to connect the UI to the backend (#69)

### Fixed
- App crash on iOS due to SceneDelegate conflict in barcode scanner library - #54

### Testing
- Acceptance tests for pantry (#70)

### Survey
- Redesigned survey to get better / more detailed answers that will help us further develop / prioritise features in next sprint.

---

## 2026-04-08  -> Sprint 0 Delivery - Project Setup
All Prototype Related issues. This phase consisted of proving most concepts worked, as well as setting up the project technologies in their entirety. UI is still very underdeveloped.
### Added
- #26 - Simple app to put on the components
- #35 - Recipe page
- #32 - Calendar page
- #22 - Database
- #29 - Save ingredients to database
- #21 - Barcode
- #39 - Finish UI mockups
- #36 - Create the database schema
- #37 - Create the UML diagram for the app
- #23 - Athentication
- #45 - Email verification on account creation
- #47 - Add tests to the prototype major
- #38 - Interviews / Survey / Demo
- #49 - README First Delivery

### Retrospective
Some of these issues should not have been created, as they are connected to the PBL, however, since they are part of work done for the app during this development phase and are present in PBL, we have decided to include them in changelog.
