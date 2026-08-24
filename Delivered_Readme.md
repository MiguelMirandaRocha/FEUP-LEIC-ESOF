# *SmartByte* Development Report

Welcome to the documentation of *SmartByte*!

This Software Development Report, tailored for LEIC-ES-2025-26, provides comprehensive details about *SmartByte*, starting from a high-level vision and going into low-level implementation decisions. 

It is organised by the following activities: 

- [Business modelling](#business-modelling)
  - [Product Vision](#product-vision)
  - [Features and Assumptions](#features-and-assumptions)
- [Requirements](#requirements)
  - [Validate Requirements](#validate-requirements)
  - [Domain model](#domain-model)
- [Architecture and Design](#architecture-and-design)
  - [Logical architecture](#logical-architecture)
  - [Physical architecture](#physical-architecture)
  - [Functional prototype](#functional-prototype)
- [Project management](#project-management)
  - [Sprint 0](#sprint-0)
  - [Sprint 1](#sprint-1)
  - [Sprint 2](#sprint-2)
  - [Sprint 3](#sprint-3)
  - [Final Release](#final-release)

Contributions are expected to be made exclusively by the initial team, but we may open them to the community, after the course, in all areas and topics: requirements, technologies, development, experimentation, testing, etc.

Please contact us!

Thank you!

- Dalton Djoesman ([daltonyuiti@hotmail.com](mailto:daltonyuiti@hotmail.com))
- Gustavo Bastos ([gustpcb1824@gmail.com](mailto:gustpcb1824@gmail.com))
- Isaac Santos ([isaac.absantos@gmail.com](mailto:isaac.absantos@gmail.com))
- Miguel Lopes ([miguellopes.ml5527@gmail.com](mailto:miguellopes.ml5527@gmail.com))
- Miguel Rocha ([miguelmirandarocha@gmail.com](mailto:miguelmirandarocha@gmail.com))

## Business Modelling

Business modeling in software development involves defining the product's vision, understanding market needs, aligning features with user expectations, and setting the groundwork for strategic planning and execution.

### Product Vision

If you want an easy way to avoid food waste and save your time, take a Smart Byte.

With a simple scan and a few clicks, you can keep track of your pantry, receive notifications of the expiring items, and get and schedule recipes that combine efficiency with sustainability.

### Features and Assumptions

#### High-Level Features

- **User Authentication**: Users can register and log in with email/password; the app shows personalized content based on the current session.
- **Personal Pantry Management**: Users can add and remove food items in their pantry and view their current inventory.
- **Product Search (Predefined Catalog)**: Users can find and add foods by searching a predefined catalog (e.g., by name and category such as carbohydrates or vegetables) and optionally filtering by brand.
- **Default Expiry Dates & Pantry Sorting**: Every food item must have an expiry date. For predefined foods, the app assigns a default/suggested shelf life (e.g., yogurt ≈ 1 week, rice ≈ 1 year), which users can adjust when adding the item. Users can sort pantry items by expiry date to see what is expiring next.
- **Meal Planning Calendar**: Users can plan recipes/meals for future dates and view scheduled recipes in a calendar.
- **Recipe Discovery**: Users can search and view recipes fetched from our populated recipes database, including key details such as title, image, ingredients list, and basic metadata when available.
- **Ingredient-Based Filtering**: Users can filter or search recipes using pantry ingredients to reduce food waste and improve meal planning.
- **Suggested Recipes**: The app can propose recipes that match current pantry items and optionally recipes that are “almost possible” (missing a few ingredients).
- **Photo Support**: Users can attach photos to pantry items; photos are intended to be stored in Firebase Storage, with references saved in the database.
- **Calendar**: Users can check in the calendar tab their planned meals easily to help manage their food and meal preparation.
- **Meal Schedule**: Users can plan a meal beforehand and check it on the calendar. When the meal is completed the ingredients are automatically removed form the pantry.

#### Assumptions and Dependencies

- **Firebase Backend Services**: The app relies on Firebase for:
  - Authentication (user identity and sessions)
  - Cloud Firestore (primary database for user data)
  - Firebase Storage (storing user-uploaded photos, if enabled)
- **Data Isolation & Security Rules**: It is assumed Firestore/Storage security rules enforce that each user can only access their own data (e.g., paths under `users/{uid}/...`).
- **Internet Connectivity (Intermittent)**:
  - The app assumes connectivity is available eventually for sync, product lookup, and recipe search.
  - Core pantry actions must remain usable offline.
- **External APIs Availability**:
  - OpenFoodFacts must be reachable to resolve barcode scans into product data.
- **Mobile Platform Capabilities**:
  - Camera access is required for barcode scanning on Android/iOS.

## Requirements

### Validate requirements

To validate the initial requirements, we surveyed 25 people aligned with our target users (people who cook at home and manage household groceries, including students and working adults). The raw data is in the [Survey](smart_byte/documentation/SmartByte-UserSurvey.csv) and the full breakdown is in the [Survey Analysis](smart_byte/documentation/survey-analysis.md).

Overall feedback was positive: **84% of answers stated they would use the app** (rated 4 or 5 out of 5). The problem is real — most people acknowledge occasional food waste and see clear value in a low-friction solution. Top motivations were reducing food waste (72%), saving money (60%), and getting meal inspiration (56%). The highest-rated features were barcode scanning (4.3/5), expiry-based recipe recommendations (4.3/5), and the digital pantry with expiry tracking (4.2/5); all of which were also most frequently cited in open responses as must-work features for daily use. The meal planning calendar and recipe rating system were the lowest-rated features.

Key learnings reflected in our PBL (backlog):

- **Prioritized PBIs**:
  - Receipt/scan-based pantry input (reduce manual typing).
  - Expiry awareness UX (color/urgency + reminders close to expiry).
  - Recipe recommendations tied to expiring ingredients.
- **Added/refined PBIs**:
  - Reduce friction when adding expiry dates (faster defaults/suggestions and easier edits).
  - Show missing ingredients clearly (bridge pantry → recipe → shopping).
  - Shopping list / “staples” list to support recurring purchases.
  - Ingredient substitution suggestions using near-expiry alternatives (when reasonable).


### Domain model

In SmartByte, a **User** is registered with a unique email and password. Each user has a **Pantry**, which acts as an inventory containing a collection of **FoodItems**. Every food item represents a specific instance of a broader **IngredientType** (which defines general details like the name, image, quantity unit, and tag) while tracking specific details like the physical quantity and expiration date.

When a user selects a **Recipe**—which includes details like title, description, image, estimated time, portions, user rating, and a difficulty rating—the required ingredients can be automatically deducted from their pantry. The system does this by matching the **RecipeIngredients** (the required amounts of specific ingredient types) and subtracting that exact quantity from the corresponding food items. Furthermore, the app can suggest recipes based on pantry items that are closest to their expiration dates. Users can then organize these recipes in a calendar by creating a **ScheduledMeal**, categorizing them by title, date, and meal type (Breakfast, Lunch, Dinner, or Snack).

![uml-domain](docs/uml-domain.png)

## Architecture and Design

### Logical Architecture

Smart Byte follows a layered architecture. The UI handles user interaction, the Business Logic processes data, and the Data Access layer communicates with external services.

![uml-logical](docs/uml-logical.png)

### Physical Architecture

The Smart Byte mobile application runs on the user's smartphone. The app is built with Flutter and runs entirely client-side, with no intermediate application server. It communicates directly with Google Firebase for user authentication and persistent data storage (pantry items, user profiles); with the our own recipes database for recipe search and suggestions; and with Open Food Facts API for barcode-based product lookup.

![uml-physical](docs/uml-physical.png)

### Functional prototype

In Sprint 0, we delivered a vertical prototype: a runnable Flutter app that connects Firebase Auth + Firestore with Open Food Facts (barcode) and the Edamam recipe API.

Key achievements

- **Authentication:** Register, login, and logout with Firebase; session drives which screen is shown.
- **Pantry:** List user foods from Firestore in real time; add items via catalog search or barcode flow.
- **Recipes:** Browse and search recipes via Edamam; open recipe pages externally.
- **Calendar:** UI for weekly/monthly views as a base for future meal planning (persistence not complete yet).

**Screenshots**

<table>
  <tr>
    <td align="center" valign="top" width="33%">
      <strong>Login</strong><br><br>
      <img src="docs/login.jpeg" alt="Login" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Scanner</strong><br><br>
      <img src="docs/scanner.jpeg" alt="Scanner" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Add Item to Pantry</strong><br><br>
      <img src="docs/add_item_pantry.jpeg" alt="Add item to pantry" width="100%"/>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%">
      <strong>Expiry Date Selector</strong><br><br>
      <img src="docs/expiry_date_selector.jpeg" alt="Expiry date selector" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Pantry</strong><br><br>
      <img src="docs/pantry.jpeg" alt="Pantry" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Recipes Page</strong><br><br>
      <img src="docs/recipes_page.jpeg" alt="Recipes page" width="100%"/>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%">
      <strong>Recipe Filter</strong><br><br>
      <img src="docs/recipe_filter.jpeg" alt="Recipe filter" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Recipe View (Part 1)</strong><br><br>
      <img src="docs/recipe_view_part1.jpeg" alt="Recipe view part 1" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Recipe View (Part 2)</strong><br><br>
      <img src="docs/recipe_view_part2.jpeg" alt="Recipe view part 2" width="100%"/>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%">
      <strong>Calendar (Part 1)</strong><br><br>
      <img src="docs/calendar_part1.jpeg" alt="Calendar part 1" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
      <strong>Calendar (Part 2)</strong><br><br>
      <img src="docs/calendar_part2.jpeg" alt="Calendar part 2" width="100%"/>
    </td>
    <td align="center" valign="top" width="33%">
    </td>
  </tr>
</table>

**Note on current functionality:** Please be aware that in this iteration, some buttons and interactive elements are not fully operational. Examples include parts of the calendar / meal planner (UI is in place, but saving and loading planned meals from the backend is still incomplete), and other flows that belong to our roadmap. These will be developed and integrated in subsequent iterations.

## Project management

### Workflow

We manage work using a GitHub Project board with a lightweight Scrum-inspired process. Work items are tracked as user stories and planned into sprint backlogs.

### Definition of Ready (DoR)

A user story is considered **Ready** when:

- It has a clear description and goal (value to the user).
- It includes a simple UI mockup or a short description of the intended UI flow (when applicable).
- It has acceptance criteria / acceptance test scenarios (Gherkin-style or equivalent).
- It has been estimated by the team.
- It is placed in the sprint/iteration backlog on the project board.

### Definition of Done (DoD)

A user story is considered **Done** when:

- The implementation is merged via a pull request that has been reviewed and approved.
- Acceptance criteria are met and basic tests/checks pass (unit/integration when applicable).
- The feature works on a real Android/iOS device (not only an emulator).
- The change does not break existing core flows (login, pantry, recipe search).

## Development Environment

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- A simulator/emulator or physical device

### Setup

1. Clone the repository:
   ```bash
   git clone git@github.com:MiguelMirandaRocha/FEUP-LEIC-ESOF.git
   cd FEUP-LEIC-ESOF/smart_byte
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Sprint 0
![happiness-sprint0](docs/happinessSprint1.jpeg)
![sprint0-board](docs/sprint0.png)
#### Retrospective
**Did well:**
- Rapid delivery from zero to a functional prototype by focusing on a vertical slice.
- Early validation of Firebase and external APIs reduced technical uncertainty.

**Do differently:**
- Break down user stories into smaller tasks earlier to enable more parallel work and smoother reviews.
- Introduce a lightweight quality checklist earlier (definition of done + basic automated checks).

**Puzzles:**
- Secure storage of third-party API credentials (Edamam) and management of rate limits/quotas.
- Final data model decisions (what belongs in Firestore vs Storage vs purely derived UI data).

### Sprint 1
![happiness-sprint1](docs/happinessSprint1.jpeg)
![sprint1-board](docs/backlogSprint1.jpeg)

**Did well**
- The ingredient core features were implemented and properly tested: Base Ingredient List, Adding ingredient based of list, adding custom user ingredients. 
- The iOS crash bug was identified and patched despite being a third-party library issue.
- The team reached a unanimous, informed decision on the Edamam MCP — even if the process took too long, we avoided introducing a dependency that would not have served us.

**Puzzles:**
- Edamam MCP Research — High Cost, No Output
- Disorganized Product Backlog (PBL)


### Sprint 2

![happiness-sprint2](docs/happinessSprint2.jpeg)


![sprint2-board](docs/backlogSprint2.jpeg)

**Did well**
- Organization improved significantly compared to Sprint 1 — the backlog was properly structured from the start, which translated directly into better focus and higher productivity.
- We are happy with the current state of the app: the core features (ingredients, recipes, barcode, notifications) are all in place. Only 1 or 2 core features missing, but with these core features developped it will be much easier.

**Puzzles:**
- Testing — we were only informed our testing approach was very insufficient one week into Sprint 2, which meant Sprint 2 still carried some of those weaknesses. Improvement is already planned for Sprint 3.
- Recipe images — we have not yet found a good way to provide images for all recipes in the app.

For a more detailed retrospective, see [Sprint 2 Retrospective](smart_byte/documentation/Sprint2-Retrospective.md).

### Sprint 3

![happiness-sprint3](docs/happinessSprint3.png)

![sprint3-board](docs/backlogSprint3.png)

**Did well**
- Maintained a rigorous testing approach and distributed tasks efficiently from the planning phase, leading to high team velocity.
- Delivered all five planned features, bringing the app to near-total feature completeness.
- Successfully designed and implemented a smart recipe recommendation algorithm that actively helps users reduce food waste.

**Do differently:**
- Account for the time and effort required for UI refinement and bug fixing during sprint planning, as we underestimated this and had to drop the Grocery List feature.

**Puzzles:**
- Grocery List Implementation — decide if this feature is strictly necessary for final delivery or if we should officially cut it from the scope to focus entirely on polishing existing features.

For a more detailed retrospective, see [Sprint 3 Retrospective](smart_byte/documentation/Sprint3-Retrospective.md).

### AI Tool Use

Throughout the ptoject we used AI with many goals, whether to simply speed up the coding part, or to present different paths we could follow. 
The prompts and models we used can be found in [this file](smart_byte/documentation/AI%20Tool%20Documentation.xlsx)

### Pitch
Quantos de vocês já pegaram em algo da dispensa, abriram, experimentaram, e pensaram: "ewh, isto está estragado"! Foram ver, e estava fora de prazo. É um problema extremamente comum. Desperdiçamos dinheiro e prejudicamos o ambiente, simplesmente porque nos esquecemos do que temos em casa.

Foi para resolver exatamente isto que criámos o Smart Byte. Muito mais do que uma simples lista do que têm em casa, é o vosso gestor de dispensa inteligente.

Com um rápido scan do código de barras enquanto fazem as compras, o produto entra na vossa despensa digital. Depois, monitorizamos tudo e enviamos notificações antes de os ingredientes se estragarem. Mas nós fomos mais longe: em vez de apenas avisar, a app sugere receitas deliciosas feitas à medida para aproveitar os alimentos que estão prestes a expirar.

Com o Smart Byte, transformamos um problema num prato incrível. É menos desperdício no caixote do lixo e mais dinheiro na vossa carteira.
Reduzam o desperdício. Poupem dinheiro. Comam bem. Bem-vindos ao Smart Byte. Muito obrigado!
