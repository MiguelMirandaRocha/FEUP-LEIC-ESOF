# ESOF T3 — Full Issue/PR Archive

AI overview + mirror of the project's original scrumboard. Comment bodies intentionally excluded (teammates' privacy); everything else — full issue/PR text, authorship, labels, reviewers, commits, merge info - included.

## Contribution Summary

| Author | Issues opened | PRs opened | PRs merged | Reviews given | Commits authored |
|---|---|---|---|---|---|
| Dalton Djoesman | 13 | 24 | 24 | 6 | 193 |
| Gustavo Bastos | 4 | 6 | 6 | 0 | 31 |
| Isaac Santos | 23 | 13 | 13 | 18 | 93 |
| Miguel Lopes | 0 | 2 | 2 | 0 | 16 |
| Miguel Rocha - myself | 67 | 12 | 12 | 0 | 28 |

## Issues

### Issue #1 — Prototype: List of currently available ingredients

- **Author:** Dalton Djoesman
- **Created:** 2026-03-11T14:28:56Z
- **Closed:** 2026-03-30T18:46:45Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Dalton Djoesman, Miguel Lopes
- **Milestone:** —

> # Feature 
> The user be able to see in a section all the ingredients that he currently have. 
> 
> ## Acceptance requirements:
> - [x] Should display only the available items, excluding the expired ones 
> - [x] Should dynamically remove used items or expired ones

---

### Issue #2 — Sort ingredients based on expiry date

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:26:19Z
- **Closed:** 2026-04-21T13:40:19Z
- **State:** CLOSED
- **Labels:** enhancement, Sprint 1
- **Assignees:** Miguel Lopes
- **Milestone:** —

> # Feature 
> 
> A button that changes the ordering onf the items in the pantry.
> 
> Can be toggled to:
> Alphabetical;
> Expiry date;
> Recent.

---

### Issue #3 — Filter recipes based on a specific ingridient

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:27:00Z
- **Closed:** 2026-04-27T13:55:02Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> *(no description)*

---

### Issue #4 — Have a list of recipes

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:30:20Z
- **Closed:** 2026-04-27T13:55:03Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> Each recipe should have: 
> - a difficulty rating;
> - an expected time for completion;
> - users also be able to rate the recipes based on how happy they are

---

### Issue #5 — Have a tab for proposed recipes based on currently available ingredients

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:30:39Z
- **Closed:** 2026-04-27T13:55:03Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> *(no description)*

---

### Issue #6 — Input the product in the app

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:35:38Z
- **Closed:** 2026-04-27T13:55:04Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> User should be able to:
> - read the qr code of an item to add it to the app
> - have pre-defined options about expiring dates, next week, next month, next two months

---

### Issue #7 — Have a tab for proposed recipes where few ingredients are missing

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:37:12Z
- **Closed:** 2026-04-27T13:55:04Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> *(no description)*

---

### Issue #8 — Notify user when ingredients are about to expire (Android)

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:37:48Z
- **Closed:** 2026-04-21T14:33:23Z
- **State:** CLOSED
- **Labels:** enhancement, Sprint 1
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> # Feature 
> A background job integration that sends the user a daily expandable notification detailing the food items in their pantry closest to expiration. The background task must run periodically using a battery-safe native job scheduler (`workmanager`). When the task wakes up, it must fetch the current user's inventory from Firebase Firestore, group identical items with the same expiration date (e.g., "3x Apple: expires in 2 days"), sort them by the closest expiration, and display up to 7 grouped items. The notification must have a collapsed state showing a brief summary and an expanded state listing the detailed items. Note: The app must request notification permissions from the user on the home screen before registering the background task.
> 
> ## Acceptance requirements ##
> - [x] **Permission Handling:** Prompt the user for notification permissions (`askForPermissionAndShow`) safely after the first UI frame renders.
> - [x] **Background Scheduler:** Implement `workmanager` to register a periodic background task (`callbackDispatcher`) that runs independently of the UI lifecycle.
> - [x] **Database Query:** Successfully authenticate and fetch the current user's food collection from Firestore from inside the isolated background thread.
> - [x] **Data Aggregation:** Group fetched items by `name` and `daysLeft` (summing their `quantity`), sort them in ascending order (soonest to expire first), and extract the top 7 groups.
> - [x] **Expandable Notification:** Use `flutter_local_notifications` to trigger a local push notification that shows a short summary when collapsed and the formatted 7-item list when dragged down/expanded.

---

### Issue #9 — Calendar tab

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:38:36Z
- **Closed:** 2026-04-27T13:55:05Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Miguel Rocha
- **Milestone:** —

> Have a calendar tab where:
> - the date where each ingredient will expire
> - Plan meals / recipes and attach them to future dates
> 
> Calendar Improvement Ideias - Single carossel row with a button to show entire month (like currently implemented below). This "zoomed out" calendar allow zooming back in to detailed weekly plan.

---

### Issue #10 — Accounts for family users

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:39:25Z
- **Closed:** 2026-04-27T13:55:05Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> *(no description)*

---

### Issue #11 — Share Recipes

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:40:37Z
- **Closed:** 2026-04-27T13:55:06Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> Users should be able to share (custom) recipes between other users

---

### Issue #12 — Inventory Onboarding

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:54:57Z
- **Closed:** 2026-04-27T13:55:06Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> Story 1 (Manual Add): As a home cook, I want to manually enter an ingredient's name and expiry date, so that I can track items bought at local markets that don't have digital receipts.
> 
> Story 2 (QR Scanner): As a busy shopper, I want to scan my supermarket receipt, so that I can instantly add multiple purchased items to my app without manual typing.
> 
> Story 3 (Inventory Management): As a user organizing my fridge, I want to delete or edit an item in my active inventory, so that my app accurately reflects what I actually have if I make a mistake.
> 
> 
> ## **User Story 1: Automated Pantry Restock via Receipt Scanning**
> 
> ### **Title:** Quick Ingredient Entry via Receipt Scanning
> 
> ### **Statement:** As a busy shopper
> 
> I want to scan the QR code on my grocery receipt using my phone's camera, So that I can automatically add all my newly purchased ingredients to my digital pantry without typing them one by one.
> 
> **Business Value:** Greatly reduces user friction in maintaining an up-to-date inventory. Saves time and encourages continuous use of the app, ensuring that the core features (expiring alerts and recipe recommendations) always have accurate data to work with.
> 
> **Assumptions / Dependencies:**
> 
> - Assumes the user grants the app permission to access the smartphone's camera.
> - Assumes the supermarket receipt contains a readable QR code with itemized data.
> - Depends on the app's backend capability to parse the QR code data and match the receipt items to the app's internal ingredient database.
> - Assumes the system can assign a default estimated expiration date based on the category of the scanned product (e.g., fresh meat = 3 days, canned beans = 1 year).
> 
> ### Scenario 1: Successfully scanning and adding ingredients (Normal)
> 
> **User Interface Mockup:**
> - A camera viewfinder screen with a highlighted scanning box.
> - Once the scan is successful, a "Review Your Items" screen appears. It displays a list of the identified ingredients, their quantities, and an auto-assigned expiration date (which the user can edit if needed).
> - A prominent "Confirm and Add to Pantry" button at the bottom.
> 
> <img width="1524" height="677" alt="Image" src="https://github.com/user-attachments/assets/5e865404-5ebb-487c-a428-40aacd7c994f" />
> 
> **Acceptance Tests:**
> 
> - Verify that the app requests and successfully opens the camera.
> - Verify that scanning a valid receipt QR code extracts the correct list of items and quantities.
> - Verify that clicking "Confirm and Add to Pantry" successfully updates the user's digital inventory database.
> 
> ### Scenario 2: Unreadable QR code or unsupported receipt (Exceptional)
> 
> **User Interface Mockup:** 
> - The user points the camera at a damaged QR code or a generic barcode that is not supported.
> - After a few seconds of trying to focus, an error modal pops up with the message: "Dont recognize"
> - The modal provides two buttons: "Try Again" and "Enter Items Manually".
> 
> <img width="1073" height="684" alt="Image" src="https://github.com/user-attachments/assets/9fb808f1-b685-470e-afcf-73eb996b3838" />
> 
> **Acceptance Tests:**
> 
> - Verify that an invalid or unreadable QR code triggers the error state instead of crashing the app.
> - Verify that tapping "Enter Items Manually" redirects the user to the manual entry form (the one your friend described in their User Story).

---

### Issue #13 — Intelligent Expiry Management

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:56:27Z
- **Closed:** 2026-04-27T13:55:07Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** —
- **Milestone:** —

> Story 1 (Push Notifications): As a forgetful homeowner, I want to receive a push notification two days before an ingredient expires, so that I have time to cook it before it spoils.
> 
> Story 2 (Visual Urgency): As a user browsing my digital pantry, I want to see items color-coded by urgency (e.g., red for expiring soon), so that I can quickly identify high-priority ingredients.
> 
> Story 3 (Waste Tracking): As a user tracking my habits, I want to mark an expired item as "thrown away," so that the app can log my food waste for future analytics.

---

### Issue #14 — Smart Recipe Engine

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:56:55Z
- **Closed:** 2026-04-27T13:55:08Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** —
- **Milestone:** —

> Story 1 (Urgent Recipes): As a user with a half-full fridge, I want the app to recommend recipes that specifically use my "red" status ingredients, so that I can prevent my food from going bad.
> 
> Story 2 (Missing Ingredients): As a home chef, I want to clearly see which ingredients I am missing for a suggested recipe, so that I know exactly what to add to my grocery list.
> 
> Story 3 (Dietary Filters): As a user with dietary restrictions, I want to filter recipe suggestions by categories so that I only see meals I actually want to eat.

---

### Issue #15 — Meal Planning & Calendar Integration

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:57:27Z
- **Closed:** 2026-04-27T13:55:08Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** —
- **Milestone:** —

> ## User Story 1: View Upcoming Planned Meals in Calendar
> 
> ## Statement
> 
> As a busy university student who lives alone and cooks their own meals I want to see my planned meals in a calendar so that I can organize what I will cook each day and avoid forgetting to use ingredients before they expire.
> 
> ## Business Value
> 
> Students and busy individuals often plan meals to save time and reduce food waste.
> 
> A calendar overview allows them to quickly understand their weekly meal plan and better manage their ingredients.
> 
> ## Assumptions / Dependencies
> 
> - The user can assign recipes to specific dates.
> - Recipes are stored in the application database.
> - The calendar interface is connected to the recipe system.
> 
> ## Scenario 1 — Normal Case
> 
> ### Description
> 
> The user checks their planned meals for the week.
> 
> ### Steps
> 
> 1. User opens the mobile application.
> 
> 2. User navigates to the Calendar tab.
> 
> 3. The calendar view loads.
> 
> 4. Days that contain planned meals display the recipe name.
> 
> 5. The user taps a day with a recipe.
> 
> 6. The recipe details page opens.
> 
> ## UI Mockup
> 
> <img width="1080" height="1358" alt="Image" src="https://github.com/user-attachments/assets/b52aefe3-d335-486a-b018-9f6273b4613d" />
> 
> ## Acceptance Tests
> 
> - The system must display the current month in the calendar.
> - Days with planned meals must show the recipe name.
> - Tapping a planned meal must open the recipe details page.
> - The calendar must load quickly.
> 
> # Scenario 2 — Exceptional Case
> 
> ### Description
> 
> The user opens the calendar but has not planned any meals yet.
> 
> ### Steps
> 
> 1. User opens the **Calendar** tab.
> 2. The calendar screen loads.
> 3. No meals are scheduled.
> 
> ## UI Mockup
> 
> <img width="993" height="1482" alt="Image" src="https://github.com/user-attachments/assets/ebd2c5ca-0365-48f7-b3d1-2d19f94d229b" />
> 
> ## Acceptance Tests
> 
> - The system must display a message when no meals are planned.
> 
> 
> ## User Story 2: Assign Recipes to Specific Days in Calendar
> 
> ## Statement
> 
> As an organized weekly planner who likes to prepare for the week ahead, I want to assign a specific recipe to a day on an in-app calendar so that I have a clear visual guide for my week's meals and know exactly what to cook.
> 
> ## Business Value
> 
> Users who proactively plan their meals are more likely to use the application daily.
> 
> Allowing users to assign recipes directly to a calendar reduces decision fatigue and bridges the gap between finding a recipe and actually cooking it.
> 
> ## Assumptions / Dependencies
> 
> - The user has saved or can access recipes within the application.
> - The calendar interface allows for interactive selections (e.g., tapping a day to add an item).
> - The database can link a specific recipe ID to a specific date and user ID.
> 
> ## Scenario 1 — Normal Case
> 
> ### Description
> 
> The user successfully assigns a saved recipe to a future date on the calendar.
> 
> ### Steps
> 
> 1. User opens the mobile application.
> 2. User navigates to the **Calendar** tab.
> 3. User taps the "+" (Add) button on a specific upcoming date.
> 4. A list of saved or suggested recipes appears.
> 5. User selects a recipe from the list.
> 6. The app confirms the selection and displays the recipe name on the chosen calendar day.
> 
> ## UI Mockup
> 
> <img width="1080" height="1358" alt="Placeholder Image: Assigning Recipe" src="[https://github.com/user-attachments/assets/placeholder-assign-recipe-normal](https://github.com/user-attachments/assets/placeholder-assign-recipe-normal)" />
> 
> ## Acceptance Tests
> 
> - The system must provide a way to add a recipe from the calendar view.
> - The system must display the user's available recipes to choose from.
> - Upon selection, the recipe must immediately appear on the selected date.
> - The scheduled meal must persist if the user closes and reopens the app.
> 
> # Scenario 2 — Exceptional Case
> 
> ### Description
> 
> The user attempts to assign a recipe to a date in the past.
> 
> ### Steps
> 
> 1. User opens the **Calendar** tab.
> 2. User scrolls to a previous week or month.
> 3. User taps the "+" (Add) button on a date that has already passed.
> 4. The system prompts a warning asking if they want to log a past meal instead of planning a future one.
> 
> ## UI Mockup
> 
> <img width="993" height="1482" alt="Placeholder Image: Past Date Warning" src="[https://github.com/user-attachments/assets/placeholder-assign-recipe-exceptional](https://github.com/user-attachments/assets/placeholder-assign-recipe-exceptional)" />
> 
> ## Acceptance Tests
> 
> - The system must detect when a selected date is earlier than the current date.
> - The system must display a warning or clarification prompt before allowing the assignment.
> 
> ---
> 
> ## User Story 3: Automatically Deduct Ingredients from Pantry
> 
> ## Statement
> 
> As an efficient meal planner who wants to save time, I want the app to automatically remove ingredients from my pantry once a scheduled recipe's date passes so that my inventory stays accurate with zero manual effort.
> 
> ## Business Value
> 
> Automating inventory management removes the tedious manual data entry that often causes users to abandon pantry-tracking apps.
> 
> Accurate pantries lead to more accurate automated shopping lists, greatly increasing the app's overall utility and user retention.
> 
> ## Assumptions / Dependencies
> 
> - The user is utilizing the in-app "Pantry" or "Inventory" feature.
> - Recipes have a structured list of ingredients with specific quantities.
> - The application has a background process or a trigger upon opening the app that checks for passed calendar dates.
> 
> ## Scenario 1 — Normal Case
> 
> ### Description
> 
> A scheduled meal's date passes, and the app automatically updates the user's pantry inventory.
> 
> ### Steps
> 
> 1. A date with a scheduled recipe passes (e.g., it is now the day after the scheduled meal).
> 2. The user opens the mobile application.
> 3. The system automatically calculates the required ingredients for yesterday's recipe.
> 4. The system subtracts those ingredient quantities from the virtual Pantry.
> 5. The user navigates to the **Pantry** tab.
> 6. The user sees their inventory is accurately updated without manual input.
> 
> ## UI Mockup
> 
> <img width="1080" height="1358" alt="Placeholder Image: Pantry Deduction Success" src="[https://github.com/user-attachments/assets/placeholder-pantry-deduction-normal](https://github.com/user-attachments/assets/placeholder-pantry-deduction-normal)" />
> 
> ## Acceptance Tests
> 
> - The system must accurately match recipe ingredients to pantry items.
> - The system must automatically trigger the deduction once the scheduled date is in the past.
> - The system must deduct the exact quantities specified in the recipe.
> 
> # Scenario 2 — Exceptional Case
> 
> ### Description
> 
> The scheduled recipe's date passes, but the virtual pantry does not have enough of a required ingredient recorded to make the deduction (e.g., it would result in a negative number).
> 
> ### Steps
> 
> 1. A date with a scheduled recipe passes.
> 2. The system attempts to deduct the ingredients from the Pantry.
> 3. The system detects that "2 cups of flour" are required, but only "1 cup of flour" is currently logged in the Pantry.
> 4. The system deducts what it can (bringing the flour balance to 0) and prevents the inventory from showing a negative number.
> 5. The app sends a minor notification or alert letting the user know their pantry might be out of sync.
> 
> ## UI Mockup
> 
> <img width="993" height="1482" alt="Placeholder Image: Pantry Negative Balance Prevention" src="[https://github.com/user-attachments/assets/placeholder-pantry-deduction-exceptional](https://github.com/user-attachments/assets/placeholder-pantry-deduction-exceptional)" />
> 
> ## Acceptance Tests
> 
> - The system must never display a negative quantity in the pantry inventory.
> - The system must deduct up to the available amount (reaching 0) if the required amount exceeds the logged inventory.
> - The system should notify the user of the inventory discrepancy.

---

### Issue #16 — User Profile & Sustainability Analytics

- **Author:** Isaac Santos
- **Created:** 2026-03-11T15:57:57Z
- **Closed:** 2026-04-27T13:55:09Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** —
- **Milestone:** —

> Story 1 (Household Sharing): As a roommate or family member, I want to share my digital pantry with another user's account, so that we don't accidentally buy the same groceries twice.
> 
> Story 2 (Favorites): As a user who loves a specific meal, I want to save recipes to a "Favorites" list, so that I can easily find and cook them again in the future.

---

### Issue #17 — Favorites Recipes section

- **Author:** Dalton Djoesman
- **Created:** 2026-03-11T17:12:34Z
- **Closed:** 2026-04-27T13:55:09Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> Section that allow users to see the recipes that he prepared and rated (liked).

---

### Issue #18 — Automatic removal of ingredients after meal

- **Author:** Isaac Santos
- **Created:** 2026-03-11T17:25:36Z
- **Closed:** 2026-04-27T13:55:10Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> *(no description)*

---

### Issue #19 — Bar code component prototype

- **Author:** Gustavo Bastos
- **Created:** 2026-03-11T17:28:58Z
- **Closed:** 2026-03-15T11:55:40Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** —
- **Milestone:** —

> # Feature 
> ## A page with a button that opens a QR code camera that can scan a food item and name it (try to extract as much information as possible).
> 
> ## Acceptance requirements ##
> - [ ]  **Botão**: abre camera
> - [ ] **Camera Interface**:  A camera scanner display
> - [ ] **Responsive Feedback:** An error message should be displayed in case of scan failure; otherwise, the food item info (name, expiry date if possible, etc.) should appear on the screen.
> Acceptance requirements

---

### Issue #20 — Prototype

- **Author:** Isaac Santos
- **Created:** 2026-03-11T17:39:32Z
- **Closed:** 2026-04-08T14:20:01Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** Miguel Rocha, Dalton Djoesman, Isaac Santos, Gustavo Bastos, Miguel Lopes
- **Milestone:** —

> This is only meant as a minimal prototype for testing every technology possible to assert what is possible and doable in out project early on.

---

### Issue #21 — Prototype: Bar code

- **Author:** Gustavo Bastos
- **Created:** 2026-03-11T17:39:56Z
- **Closed:** 2026-03-18T15:15:19Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —

> # Feature 
> A page with a button that opens a bar code camera that can scan a food item and name it (try to extract as much information as possible).
> 
> ## Acceptance requirements
> - [x]  **Button**: Opens camera
> - [x] **Camera Interface**:  A camera scanner display
> - [x] **Responsive Feedback:** An error message should be displayed in case of scan failure; otherwise, the food item info (name, expiry date if possible, etc.) should appear on the screen.

---

### Issue #22 — Prototype: Database

- **Author:** Gustavo Bastos
- **Created:** 2026-03-11T17:56:33Z
- **Closed:** 2026-03-18T15:18:05Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> # Feature 
> Link our project to a database created in the Firebase software.

---

### Issue #23 — Prototype: Authentication 

- **Author:** Gustavo Bastos
- **Created:** 2026-03-11T18:06:55Z
- **Closed:** 2026-03-20T09:13:21Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> # Feature 
> ## A page with two text field inputs, one for the account email and the other for the password (this one should be secret; hide the characters). A toggle that selects between login and sign-in options. In login mode, the app must indicate if the account already exists and show a validating message in case of successful registration. Note: There must be a verification process (email to see if the account email is valid). On the other hand, in sign-in mode, there must be an error message for non-matching credentials and a message of "user logged" when things work as expected. Note: Authentication should use Firebase.
> 
> ## Acceptance requirements ##
> - [x]  **Login/sign-in toggle**: switch between sign-in and login mode
> - [x] **Text Fields:** inputs for Gmail and user password (this one should have all characters hidden)
> - [x] **Verify Button:** button to email to verify user (in sign-in mode)
> - [x] **Submit Button:** a button to process login or sign-in inputs
> - [x] **Error Messages**: an alertDialog that shows "account already exists" and "non-matching credentials" errors
> - [x] **Validation pop-ups/messages:** an alertDialog that reports the successful completion of the sign-in or login process

---

### Issue #24 — Prototype Authentication

- **Author:** Dalton Djoesman
- **Created:** 2026-03-12T12:31:19Z
- **Closed:** 2026-04-27T13:55:11Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** —
- **Milestone:** —

> ### Description / User Story
> 
> **As a** user of the app,
> **I want** to be able to create an account and log in securely,
> **So that** I can access my personal information and have a personalized experience.
> 
> ### Acceptance Criteria
> 
> **User Registration (Sign Up)**
> 
> * [ ] The user must be able to sign up using Name, Email, and Password.
> * [ ] The email must be validated for proper formatting (e.g., `name@domain.com`).
> * [ ] The password must be at least 8 characters long, containing at least one uppercase letter, one number, and one special character.
> * [ ] If the email is already registered, the system must display a clear error message: *"This email is already in use"*.
> 
> **User Login**
> 
> * [ ] The user must be able to log in using Email and Password.
> * [ ] If credentials are correct, the user must be redirected to the Home screen.
> * [ ] If the email or password is incorrect, display the message: *"Invalid email or password"*.
> 
> **Session & Security**
> 
> * [ ] The user's session must remain active after closing the app (using tokens, e.g., JWT).
> * [ ] The user must have a "Logout" option on the settings/profile screen to end the current session.
> 
> ### Out of Scope
> 
> *(What will NOT be done in this issue to maintain scope and focus)*
> 
> * Social Login (Google, Apple, Facebook) - *To be handled in a future issue.*
> * Password Recovery ("Forgot Password") - *To be handled in a future issue.*
> * Email or SMS account confirmation / Two-Factor Authentication (2FA).
> 
> ### Technical Notes (Developer Checklist)
> 
> * [ ] Passwords must **never** be stored in plain text in the database (use hashing algorithms like *bcrypt* or *Argon2*).
> * [ ] Implement JWT (JSON Web Tokens) or a secure session cookie for API session management.
> * [ ] Ensure all API calls for authentication are strictly made over HTTPS.

---

### Issue #25 — Prototype: Prototype Delivery

- **Author:** Dalton Djoesman
- **Created:** 2026-03-14T10:36:53Z
- **Closed:** 2026-04-07T20:09:13Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Miguel Rocha, Dalton Djoesman, Isaac Santos, Gustavo Bastos, Miguel Lopes
- **Milestone:** —

> Branch that represents our prototype delivery

---

### Issue #26 — Prototype: Simple app to put on the components

- **Author:** Isaac Santos
- **Created:** 2026-03-14T10:45:52Z
- **Closed:** 2026-04-05T21:22:54Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Isaac Santos
- **Milestone:** —

> # Feature
> 
> A polished, interactive frontend shell that connects our main screens. This prototype will act as the "house" for our components. When ready, we will assemble all of our components into this simple app to finalize the prototype.
> 
> ## Acceptance requirements
> 
> - [x] Base Navigation: A working menu (e.g., a bottom tab bar) to navigate between the primary views: My Pantry, Add Item, and Recipes.
> 
> - [x] Screen Layouts: Attractive, styled page structures for the main views, ready to display either mocked data or our specific working components (like the barcode scanner).
> 
> - [x] UI/UX Polish: Apply a consistent, clean color scheme and typography so the app looks presentable and feels like a cohesive, well-designed product for demonstration purposes.
> 
> - [x] Responsive Layout: The interface scales cleanly to fit standard mobile phone dimensions for a realistic demonstration.

---

### Issue #27 — Prototype: Set-up

- **Author:** Dalton Djoesman
- **Created:** 2026-03-14T10:50:31Z
- **Closed:** 2026-03-18T15:17:51Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Create the initial flutter structure

---

### Issue #29 — Prototype: Save ingredient to database

- **Author:** Dalton Djoesman
- **Created:** 2026-03-14T11:52:03Z
- **Closed:** 2026-03-18T15:15:01Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Inplementation of the button component to add ingredients to the database

---

### Issue #32 — Prototype: Calendar page

- **Author:** Isaac Santos
- **Created:** 2026-03-16T16:11:57Z
- **Closed:** 2026-03-18T15:14:20Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —

> # Feature
> Simple calendar display page for future planning and checking meals.
> 
> ## Acceptance Requirements:
> - [ ] Uses google calendar api
> - [x] Page layout implemented

---

### Issue #35 — Prototype: Recipe page

- **Author:** Dalton Djoesman
- **Created:** 2026-03-18T15:08:55Z
- **Closed:** 2026-04-01T23:42:21Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Isaac Santos, Miguel Lopes
- **Milestone:** —

> # Feature
> This page showcases recipe suggestions, 
> taking into account featured items, appetizers, and quick and easy recipes.
> Have a look in the planned visualization.
> ## Acceptance requirements
> - [ ] open the recipe
> - [ ] separate the different recipes 
> <img src="https://github.com/user-attachments/assets/bcd43388-ed73-42f0-a4de-d2f5b593fa7d" width="300" />

---

### Issue #36 — Prototype: Create the Database Schema

- **Author:** Miguel Rocha
- **Created:** 2026-03-18T15:16:40Z
- **Closed:** 2026-04-05T22:04:48Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Miguel Rocha
- **Milestone:** —

> # Feature
> Creates the appropriate schema that the application will use.
> 
> The database should be appropriate for app use, meaning there should exist recipes to be done in certain days. Each recipe should have a list of ingredients that it uses and a step by step implementation, as well as a descriptive image, future local reviews. Ingredients exist, have units associated to them, and can be part of "Groups", like meat, fish, dairy, etc. 
> 
> Database schema is not hardly enforced - NoSQL
> ## Acceptance test: 
> 
> - [ ] There should exist many different types of ingredients
> - [ ] There should be a proper list of Groups of ingredients

---

### Issue #37 — Prototype: Create UML diagram for the app

- **Author:** Miguel Rocha
- **Created:** 2026-03-18T15:27:17Z
- **Closed:** 2026-04-05T21:31:14Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —

> # Feature 
> Dashboard guidance: "Only domain concepts. Domain is well described and modelled. Textual description supports the UML diagram. UML correctness." 
> 
> ## Acceptance Requirement:
> 
> - [ ] UML is according to provided rules and is correct

---

### Issue #38 — Prototype: Interviews / Survey / Demo

- **Author:** Miguel Rocha
- **Created:** 2026-03-18T15:47:40Z
- **Closed:** 2026-04-07T19:39:55Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Miguel Rocha, Dalton Djoesman, Isaac Santos, Gustavo Bastos, Miguel Lopes
- **Milestone:** —

> # Feature
> Complete the following dashboard task: 
> "Select persons from your app's target users and do one of the following: 2-3 interviews, or 8-12 surveys, or 2-3 demos. Collect the feedback and reflect it in the PBL, refining it, by reordering PBIs, adding new ones, etc."
> 
> The current Idea is to ask 2-3 random persons of FEUP's B hallway about the app and their ideias for it. Record their answers in a markdown file and review app approach.

---

### Issue #39 — Prototype: Finish UI Mockups

- **Author:** Miguel Rocha
- **Created:** 2026-03-18T15:57:39Z
- **Closed:** 2026-04-05T21:31:40Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> # Feature
> Finish the UI mockups, as per dashboard specification: 
> "Most representative and differentiating user interface mockups. Intuitive. Well crafted. UI navigation is explicit."
> 
> ## Acceptance requirements:
> 
> - [ ] Entire team agrees the Mockups represent the way the app will look in the future.

---

### Issue #44 — Offline-First

- **Author:** Dalton Djoesman
- **Created:** 2026-04-02T13:41:30Z
- **Closed:** 2026-04-27T13:55:11Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> ### Description
> Currently, the application relies on an active internet connection to manage food items. To improve the user experience and ensure availability in any scenario, we need to migrate the add/remove food functionality to an Offline-First approach.
> 
> User actions should be saved locally immediately and synced with the backend in the background once a connection is established. To handle version conflicts between the local device and the server, we will implement a Last Write Wins (LWW) / Last Update Wins strategy based on timestamps.
> 
> ### Acceptance Criteria
> - Add Food Offline: The user must be able to add a new food item without an internet connection. The item should appear immediately in the local UI list.
> 
> - Remove Food Offline: The user must be able to delete a food item without an internet connection. The item should disappear immediately from the UI.
> 
> - Background Sync: As soon as the device detects an active network connection, the app must automatically push the queue of pending changes (additions and deletions) to the backend.
> 
> - Conflict Resolution (Last Update Wins): If the same food record is modified in multiple environments (e.g., the user edited it offline on the mobile app, but the same item was updated via the web dashboard), the system must compare the modification timestamp (updated_at). The record with the most recent timestamp must overwrite the older one.
> 
> - Visual Feedback (Optional but recommended): Display a small UI indicator (e.g., a pending cloud icon) on food items that are saved locally but have not yet synced with the server.

---

### Issue #45 — Prototype: Implement email verification on account creation

- **Author:** Dalton Djoesman
- **Created:** 2026-04-02T14:12:31Z
- **Closed:** 2026-04-02T14:18:42Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> ### Context and Problem
> Currently, our registration flow allows users to create an account using any email address, including fake, non-existent, or third-party emails. Since there is no validation step in place, this compromises our platform's security, affects future communication with users, and harms the integrity of our database.
> 
> ### Objective
> Ensure that all newly created accounts genuinely belong to the person registering and that the provided email is real and accessible. To achieve this, we need to implement an email verification system that sends a link to the user.

---

### Issue #47 — Prototype: Add tests to the prototype major

- **Author:** Isaac Santos
- **Created:** 2026-04-02T17:09:09Z
- **Closed:** 2026-04-06T21:57:59Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** Isaac Santos
- **Milestone:** —

> # Feature
> 
> Create tests for the major mechanics of the prototype delivery and ensure no code is unsafe or weak.

---

### Issue #49 — Prototype: Read me first delivery

- **Author:** Dalton Djoesman
- **Created:** 2026-04-04T09:39:17Z
- **Closed:** 2026-04-05T21:28:42Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> - [x] Vertical prototype
> - [x] Product vision
> - [x] Features and Assumptions
> - [x] Logical architecture + (uml2)
> - [x] Physical architecture + (uml3)
> - [x] project management
> - [x] Domain model + (uml)
> - [x] sprint zero

---

### Issue #52 — Test Edamam MCP Recipe Integration

- **Author:** Miguel Rocha
- **Created:** 2026-04-08T13:36:00Z
- **Closed:** 2026-04-15T13:26:12Z
- **State:** CLOSED
- **Labels:** enhancement, Sprint 1
- **Assignees:** Dalton Djoesman, Isaac Santos
- **Milestone:** —

> # Feature
> Search and decide whether we should implement the edamam MCP into out project for better search and recommended recipes feature.

---

### Issue #53 — Create User Profile Page

- **Author:** Miguel Rocha
- **Created:** 2026-04-08T14:06:19Z
- **Closed:** 2026-04-27T13:55:12Z
- **State:** CLOSED
- **Labels:** enhancement
- **Assignees:** —
- **Milestone:** —

> Create User Profile Page, where he can add profile picture, and change personal settings

---

### Issue #54 — BugFix - App does not open on iOS

- **Author:** Miguel Rocha
- **Created:** 2026-04-15T13:34:12Z
- **Closed:** 2026-04-15T14:09:42Z
- **State:** CLOSED
- **Labels:** Sprint 1
- **Assignees:** Miguel Rocha
- **Milestone:** —

> The app currently does not open in iOS. Find out the bug and fix.

---

### Issue #56 — Improve Testing

- **Author:** Miguel Rocha
- **Created:** 2026-04-15T14:59:46Z
- **Closed:** 2026-04-27T13:55:12Z
- **State:** CLOSED
- **Labels:** —
- **Assignees:** —
- **Milestone:** —

> Implement Tests for features available until the end of Sprint 1: 
> 
> Integration Tests
> - [ ] Logging Out - When the User clicks the top right logging out button, he gets re-routed to the main log-in screen
> - [ ] Recipe Search Works - Clicking the Receitas tab shows recipes - Loaded from edamam API (for now)
> - [ ] Recipe Clicking Opens Link - Clicking one of the Recipes open a link showing the recipe
> - [ ] Camera Opens - Clicking the "Open Scanner" button on the "Scanner" tab opens the camera
> 
> Widget Tests
> 
> - [ ] Pantry loads items
> - [ ] Login Shows error on wrong credentials

---

### Issue #57 — Digital Pantry Inventory

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T13:56:17Z
- **Closed:** 2026-05-27T17:20:03Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # **User story: Digital Pantry Inventory**
> 
> ### **Statement:** 
> As a home cook, I want to be able track the items available in my pantry and which ones are about to expire so that I stop wasting food and always have needed ingredients available. 
> 
> ### **Business Value:** 
> 
> &emsp;**MUST HAVE:** core feature of app since users need to track pantry items; 
> 
> &emsp;Reduces food waste; 
> 
> &emsp;Helps users manage groceries efficiently.
> 
> ### **Assumptions / Dependencies:** 
> 
> - Assumes ease of adding / removing items from digital pantry; 
> 
> - Assumes user has an account; 
> 
> - Depends on having previously added existing pantry items to the app; 
> 
> - Depends on system having access to current date to track expiration.
> 
> ## **Scenario 1:** Adding a new item to the database (normal)
> 
> **UI Mockup**: A simple form with needed fields: 
> 
> - Item name (from dropdown menu);
> - Quantity (with units);
> - Expiration Date;
> 
> It should also have a large “Add to inventory” Button at the bottom. 
> 
> <img width="200"  alt="Image" src="https://github.com/user-attachments/assets/afdfe8c4-3427-456e-81e6-43fa126bedc2" />
> 
> **Note** It does not have to visually look like this. Color pallete can be changed and design can be improved. 
> 
> ### **Acceptance Tests:**
> 
> Feature: Pantry inventory management
> 
> **Scenario:** User adds a valid pantry item
> **Given** the user is logged into the application
> And the user is on the "Add Pantry Item" page
> **When** the user selects "Milk" from the item dropdown
> And enters quantity "1"
> And selects expiration date "2026-03-20"
> And clicks "Add to inventory"
> **Then** the item should appear in the pantry inventory
> 
> ## Scenario 2: Item added to database has expired (exceptional)
> 
> **UI Mockup**: A simple form with needed fields: 
> 
> - Item name (from dropdown menu);
> - Quantity (with units);
> - Expiration Date;
>     - Past dates should be greyed out. If user selects past date, it should warn user that product is expired. User should, however, still be allowed to add the item.
> 
> After clicking the large add to inventory button at the bottom, user should be re-warned about item being expired and asked for confirmation.
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/b297186d-2943-4f04-ae15-98a1da718998" />
> 
> **Acceptance tests:** 
> 
> Item should be added with a tag that says expired. 
> 
> **Scenario:** User adds an expired item
> **Given** the user is on the "Add Pantry Item" page
> **When** the user selects expiration date "2024-01-01"
> **Then** the system should warn the user that the item is expired
> **When** the user confirms adding the item
> **Then** the item should be added with the tag "Expired"
> 
> ## Scenario 3: Item user wants to add is not in dropdown (exceptional)
> 
> **UI Mockup**: Dropdown with items available, and a “+” button to add items to list of available items. This makes item also available to add to recipes. User should select units tied to new item. 
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/73f8ea87-00c0-40f1-b163-f67981ec6f0a" />
> 
> **Acceptance tests:**
> 
> **Feature**: Creating new ingredient
> 
> **Scenario**: Add a new ingredient that is not in the dropdown list
>   **Given** the user is on the "Add Pantry Item" page
>   **When** the user opens the item dropdown menu
>   And the desired item is not listed
>   And the user clicks the "+" button to add a new item
>   And the user enters the item name "Quinoa"
>   And the user selects the unit "grams"
>   And confirms creating the new item
>   **Then** the new item "Quinoa" should be added to the list of available items
>   And "Quinoa" should appear in the dropdown menu
>   And "Quinoa" should be available to be used in recipes

---

### Issue #58 — Recipe's User Rating

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T14:06:05Z
- **Closed:** 2026-05-27T17:19:04Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # User story: Recipe rating system
> 
> ### **Statement:** 
> As a user of the app, I want to be able to rate recipes after making them using a star system so that the system can stop recommending the ones I disliked. 
> 
> ### **Business value:** 
> 
> &emsp;**High -** Enables better user experience of app because user will be more likely to receive recommendations that align with their liking. 
> 
> ### **Assumptions / Dependencies:** 
> 
> - The recommendation system uses ratings to influence suggestions; 
> 
> - Users can update ratings of recipes quickly; 
> 
> ## Scenario 1: User rates a recipe (normal)
> 
> **UI Mockup:** Users can click the icon with 5 stars on the star which better corresponds to their rating of the recipe. 
> 
> <img width="200"  alt="Image" src="https://github.com/user-attachments/assets/d7b322c6-d68d-4da6-9ec4-edacb1ea73be" />
> 
> **Acceptance tests:** 
> 
> **Feature**: Recipe rating system
> 
> **Scenario**: User rates a completed recipe
> **Given** the user has the recipe page opened
> **When** the user selects a rating of 4 stars
> **Then** the system should store the rating
> And the rating should be associated with the user and the recipe
> 
> ## Scenario 2: User rates a recipe with 1 star (exceptional)
> 
> **UI Mockup:** Users can click the icon with 5 stars on the star which better corresponds to their rating of the recipe. After selecting 1 star (lowest), users should be prompted about removing that recipe from suggestions - because they clearly did not enjoy it. 
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/6b1cc977-ea28-41e8-a8b0-37db79d04c1d" />
> 
> **Acceptance tests:** 
> 
> **Feature**: Recipe rating system
> 
> **Scenario**: User gives a recipe a 1-star rating
> **Given** the user is viewing the recipe page for "Bacalhau à Brás"
> **When** the user selects a rating of 1 star
> **Then** the system should prompt the user to completely remove the recipe from future recommendations
> **When** the user confirms the action
> **Then** the system should store the 1-star rating
> And the recipe should no longer be recommended to that user

---

### Issue #59 — Recipe's Nutritional Rating

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T14:19:38Z
- **Closed:** 2026-05-27T17:18:47Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # **User Story: Viewing Nutritional Information of a Meal**
> 
> ### **Statement**:
> As a health conscious user, I want to be able to view the nutritional information of a meal or recipe, so that I can make informed decisions on what to eat according to my nutritional goals.
> 
> ### **Business Value**:
> &emsp;Provides transparency on the nutritional value of meals, helping users track calories and nutrients. This increases the app’s value for users who follow diets or fitness plans by making it easier to maintain long-term engagement and healthier eating habits.
> 
> ### **Assumptions / Dependencies**
> 
> - Depends on the recipe database containing nutritional data for the meals
> - Assumes users can access recips (either from the recipe list, calendar, or meal planner)
> - Assumes nutritional values are presented per serving and can be adjusted based on how many proportions will be made. 
> 
> ## **Scenario 1: Viewing nutritional information for a meal**
> 
> **User Interface Mockup:**
> 
> The user opens a recipe from the recipe list or weekly calendar.
> 
> The Recipe Details Screen shows the meal image, ingredients, and cooking instructions.
> 
> Below the ingredients section, a “Nutritional Information” panel displays key values such as: Calories, Protein, Carbohydrates, Fat, Sugar, Fiber
> 
> A “per Serving / total meal” toggle allows the user to change how values are displayed.
> 
> **Acceptance Tests**
> 
> - Verify that selecting a recipe opens the recipe details page.
> - Verify that the nutritional information panel displays the nutritional information.
> - Verify that switching between Per Serving and Total Meal updates the nutritional values correctly.
> - Verify that the displayed nutrients correspond to the ingredients and quantities of the recipe.
> 
> ## **Scenario 2: Nutritional information unavailable**
> 
> **User Interface Mockup:**
> 
> The user opens a recipe that contains ingredients without nutritional data.
> 
> In the Nutritional Information panel, instead of values the user sees a message:
> 
> **“Nutritional information is currently unavailable for this recipe."**
> 
> User should then be able to manually input total calories per serving - based on his personal calculations. A message should appear on the recipe page stating the calorie count was added by the user. 
> 
> **Acceptance Tests**
> 
> - Verify that the user is clearly informed that the nutritional information cannot be calculated.
> - Verify that the user can manually input calorie count per serving. 
> - Verify that the warning message appears when manually inputted data appears.

---

### Issue #60 — Ingredient Expiry

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T14:42:45Z
- **Closed:** 2026-05-27T17:29:00Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # **User Story 2: Identify Ingredients That Are About to Expire**
> 
> **Statement:**
> 
> As a user who is sustainability conscious, I want to see which ingredients are going to expire soon, so that I can prioritize using them and avoid food waste.
> 
> ### **Business Value**
> 
> &emsp;Helps users reduce food waste and save money by highlighting ingredients that should be used soon. This feature encourages smarter meal planning and maximizes the value of each ingredient by ensuring it is used before it expires.
> 
> ### **Assumptions / Dependencies**
> 
> - Assumes ingredients added to the digital pantry include an expiration date.
> - Assumes users can access a pantry inventory screen.
> - Depends on the system’s ability to track and compare expiration dates with the current date.
> 
> 
> ## **Scenario 1: Viewing ingredients ordered by expiration date**
> 
> **User Interface Mockup:**
> 
> The user opens the Digital Pantry screen.
> 
> Ingredients are displayed in a grid ordered by how close they are to expiring, with the items that are closest to their expiry date at the top. (repeated items are positioned relative to the one closest to expiry)
> 
> Each ingredient item in the list displays: Ingredient name, quantity and ,expiration date
> 
> For quick visualization, each item includes a horizontal bar indicating "freshness" - how close it is to expiring. 
> 
> The expiration bar gradually fills and changes color as the ingredient approaches its expiration date:
> 
> **[green]** Low bar level - ingredient is still fresh
> 
> **[yellow]** Half filled bar - ingredient is approaching expiration
> 
> **[red]** Almost full bar - ingredient is close to expiring
> 
> **[purple]** Full bar - ingredient is expired
> 
> Users can tap an ingredient to view or edit its details.
> 
> **Acceptance Tests**
> 
> - Verify that ingredients are automatically ordered by the closest expiration date first.
> - Verify that each ingredient displays an expiration progress bar.
> - Verify that the bar fill level increases and color changes as the expiration date approaches.
> - Verify that tapping an ingredient opens its detail/edit screen.
> 
> ## **Scenario 2: Ingredient without an expiration date**
> 
> **User Interface Mockup**
> 
> The user opens the digital pantry screen, and one or more ingredients do not have an expiration date assigned.
> 
> For those ingredients:
> 
> The expiration bar is not displayed. Instead, a message appears below the ingredient name: “Expiration date not set.”
> 
> If the user clicks the item, its detail/edit screen opens and the user can add a date.
> 
> Acceptance Tests
> 
> - Verify that ingredients without expiration dates do not display an expiration progress bar.
> - Verify that the message “Expiration date not set” is displayed.
> - Verify that selecting the item opens the detail/edit screen.
> - Verify that after adding an expiration date, the ingredient is repositioned in the list according to the new expiration date

---

### Issue #61 — Meal Planning & Smart Grocery List

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T14:50:46Z
- **Closed:** —
- **State:** OPEN
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # **User Story: Meal Planning & Smart Grocery List**
> 
> ### **Statement:**
> 
> As a busy professional, I want to schedule recipes in a weekly calendar and automatically get a shopping list for the missing ingredients, so that I save time planning meals and only buy exactly what I need at the supermarket.
> 
> **Business Value:** 
> 
> - Reduces the time spent planning weekly meals, prevents the user from buying unnecessary items, and ensures they have all the required ingredients for the planned recipes.
> - **Could-Have** - Nice feature, especially the planning part. Regarding shopping list, not an extreme priority.
> 
> **Assumptions / Dependencies:**
> 
> - Assumes the user has already registered their currently available ingredients in the app's pantry.
> - Assumes the app can calculate the difference between the ingredients required for the scheduled recipe and the current pantry inventory.
> - Depends on the app's recipe database having accurate ingredient quantities.
> 
> ## Scenario 1: Successfully scheduling a meal and getting a list (Normal)
> 
> **User Interface Mockup:** A calendar view where tapping a specific day opens a "Schedule Recipe" modal.
> 
> - Once scheduled, a "Generate Shopping List" button becomes visible at the bottom of the calendar view.
> - Clicking the button opens a form to select how far ahead you want to buy the items: 1 week, 2 weeks, 1 month, or a selected date.
> - Clicking the date opens a clean list with check-boxes showing only the ingredients needed for the scheduled recipes that are *not* currently in the digital pantry / not enough.
> 
> **Acceptance Tests:**
> 
> - Verify that adding a recipe to a specific day correctly displays it on the calendar.
> - Verify that the generated shopping list *only* includes ingredients required for the scheduled recipes.
> - Verify that ingredients already present in the user's digital pantry (with sufficient quantity) are excluded from the shopping list.
> 
> ### Scenario 2: Trying to generate a grocery list with an empty calendar (Exceptional)
> 
> **User Interface Mockup:** The calendar view is completely empty (no recipes scheduled).
> 
> - The user taps the "Generate Shopping List" icon in the navigation bar.
> - A friendly pop-up alert appears: "Your calendar is empty! Please schedule some meals first to generate a smart grocery list", along with an "Explore Recipes" button.
> 
> **Acceptance Tests:**
> 
> - Verify that if no recipes are scheduled for the upcoming week, the app prevents the creation of a blank shopping list.
> - Verify that the correct warning message and redirection button are displayed to guide the user.

---

### Issue #62 — Add Ingredient via Barcode

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T14:58:00Z
- **Closed:** 2026-05-27T17:18:15Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # **User Story: Adding Pantry Ingredient via Barcode Scanning**
> 
> ### **Statement:**
> 
> As a busy shopper, I want to scan the barcode on my grocery items using my camera, while filling the shopping cart, so that I can quickly add it to my pantry without typing anything. 
> 
> ### **Business Value:** 
> Removes the friction of manually searching and entering ingredient details. Encourages users to keep their pantry up to date, which directly improves the user experience. 
> 
> ### **Assumptions / Dependencies:**
> 
> - Assumes the user grants the app permission to access the smartphone's camera.
> - The product must have a reliable barcode.
> - Assumes the API has the ingredient's barcode to identify item.
> - Assumes the system can assign a default estimated expiration date based on the category of the scanned product (e.g., fresh meat = 3 days, canned beans = 1 year), or that user selects the expiry date manually on item-add.
> 
> ## Scenario 1: Successfully scanning and adding ingredients (Normal)
> 
> The user points the camera at a product barcode. The app identifies the product, and shows a confirmation card pre-filled with the product's name, image, brand, and package size. The user sets the quantity and expiry date and confirms, adding the item to the pantry. 
> 
> **User Interface Mockup:** A camera viewfinder screen with a highlighted scanning box.
> 
> - Once the scan is successful, a confirmation screen appears. It displays the identified item, allows adding a brand to it, allows selecting quantity and expiry dates.
> - A prominent "Confirm and Add to Pantry" button at the bottom.
> 
> **Acceptance Tests:**
> 
> **Given** the user is on the scanner screen and has granted camera permission
> **When** they point the camera at a valid product barcode
> **Then** the app identifies the product and displays a confirmation card with the product name, image, and any available details pre-filled.
> 
> **Given** the confirmation card is displayed
> **When** the user sets the quantity and expiry date and taps "Add to Pantry"
> **Then** the item is added to their pantry and a success message is shown.
> 
> **Given** the product's expiry date is not available from the product database
> **When** the confirmation card is displayed
> **Then** the user is offered suggested shelf-life options (e.g. 1 week, 1 month) to choose from, or can pick a custom date. 
> 
> ## Scenario 2: Unrecognized Barcode (Exceptional)
> 
> The user scans a barcode but the product is not found in the database, or the barcode is damaged and cannot be read. The app shows an error and the user is prompted to add the ingredient manually via the Search tab.
> 
> **User Interface Mockup:** The user points the camera at a damaged barcode or one that is not supported.
> 
> - After a few seconds of trying to focus, an error modal pops up with the message: "We couldn't read this barcode clearly. Please try moving closer or adjusting the lighting."
> - The modal provides two buttons: "Try Again" and "Enter Items Manually".
> 
> **Acceptance Tests:**
> 
>   **Given** the user scans a barcode that is not in the product database                                                                      
>   **When** the lookup completes                                         
>   **Then** an error message is shown informing the user the product was not recognised, and they are directed to add it manually using the Search tab.
> 
> **Given** there is no internet connection when the user attempts a scan
> **When** the lookup is attempted
> **Then** the app shows a clear message that the lookup failed due to no connection, without crashing.

---

### Issue #63 — Recipe Recomendation based on Ingredients

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T15:24:09Z
- **Closed:** —
- **State:** OPEN
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # User Story: Effortless cooking decisions based on expiring ingredients
> 
> ### **Statement:**
> 
> As a lazy and scatterbrain person that likes to cook, I want to be able to choose instantly between food recipes suggestions that contain items close to their expiration date so that I can avoid wasting money and food without much effort.
> 
> ### **Business Value:**
> 
> It becomes easier to make smart and fast decisions about the next meal to be cooked.
> 
> **Assumptions / Dependencies:**
> 
> - Depends on the user keeping track of their pantry items, logging all new items (with their quantity and expiration date) and removing the consumed ones.
> - Assumes a platform able to associate food items near to their expiration day to possible meals that use them.
> 
> ## **Scenario 1: Get the best and fastest meal suggestions for consuming food items closer to their expiration date (Normal)**
> 
> **UI Mockup:**
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/90c067eb-656d-494c-9269-e877141e1703" />
> 
> **Acceptance Tests:** 
> 
> **Given** user is logged in the app and has their pantry updated 
> **When** they enter main page 
> **Then** a carousel is displayed with cooking recipes containing most of the food items near to their expiration day.
> 
> ## **Scenario 2 : All available meal suggestions need food items that are not in the pantry (exceptional)**
> 
> **Feature**: The carousel same from scenario 1, but ordered by the smallest number of missing items, which are indicated in the recipe.
> 
> **UI Mockup:**
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/09847c0d-3a74-417e-8e41-aad8bef20d00" />
> 
> **Acceptance Tests:** 
> **Given** user is logged in the app and has their pantry updated 
> **When** they enter main page 
> **Then** a carousel is displayed with the top 10 cooking recipes containing most of the food items near to their expiration day and  the smallest number of missing items.

---

### Issue #64 — Ingredient Expiry Notification

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:06:27Z
- **Closed:** 2026-05-27T17:16:33Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> # User Story: Ingredient Expiry Notification
> 
> ### **Statement:**
> 
> As a disorganized person that needs to cook but struggles to manage the pantry, I want to receive notifications listing the ingredients closest to expiring so that I never waste food. 
> 
> ### **Business Value:**
> 
> Reminds the user of what ingredients should be prioritized in order to avoid waste without requiring the user to open the app.
> 
> ### **Assumptions / Dependencies:**
> 
> - Depends on the user keeping their pantry up to date (items logged with expiry dates)
> - Depends a platform able to notify food items near to their expiration date.
> 
> ---
> 
> ## **Scenario 1: User opens the notification bar and sees notification warning about items expiring (Normal)**
> 
> **Feature** : Notification reminding items are about to expire. Clicking notification opens app on a screen with list of ingredients expiring in next 24 hours.
> 
> **Notification behaviour:**                                                                                                                 
> - Collapsed: shows "You have N items expiring soon. Expand to see list!" or the single item expiring, if applicable.                                                            
> - Expanded: bullet list of up to 7 groups of items, formatted as:
>   - 3x Apple: expired 2 day(s) ago
>   - Milk: expires today!
>   - Cheese: expires in 5 days
> 
> **UI Mockup:**
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/cbd7a4c6-6942-4281-85e1-73aaed72781b" />
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/1f48b569-e1a9-4e57-87c5-75d51ac83daf" />
> 
> ### **Acceptance Tests:**
> 
> **Given** user is logged in the app and has their pantry items with expiry dates set 
> **When** the background task runs
> **Then** they see a notification (of the app) containing a list with up to 7 items, sorted from soonest-to-expire to latests
> 
> **Given** two pantry entries share the same name and expire on the same day
> **When** the notification is built
> **Then** they appear as a single line prefixed with their combined quantity (e.g. -3x Apples expire tomorrow!)
> 
> **Given** the user's pantry is empty or no items have an expiry date set
> **When** the background task runs
> **Then** no notification is fired.
> 
> --- 
> ## **Scenario 2: Some items in the notification have already expired (Exceptional)**
> 
> **Feature** : The same notification from Scenario 1, but items past their expiry date are included in the list with a text label indicating how long ago they expired, so the user knows they should be removed from the pantry.
> 
> **UI Mockup:**
> 
> <img width="200" alt="Image" src="https://github.com/user-attachments/assets/9714dd84-9192-45cd-bf9a-7f5e526bf526" />
> 
> **Acceptance Tests:**
> 
> **Given** the user is logged in and has pantry items with at least one expiry date in the past                                                                                                                  
> **When** the background task runs
> **Then** the expired items appear in the notification list with a message, sorted before non-expired items (soonest-expired first). 
> 
> **Given** all items in the pantry are expired
> **When** the background task runs
> **Then** the notification still fires listing all expired items with their respective expired labels.

---

### Issue #65 — Pantry - Create list of ingredients

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:28:02Z
- **Closed:** 2026-04-18T18:05:05Z
- **State:** CLOSED
- **Labels:** Database, Sprint 1
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Create a list of base ingredients users will be able to choose from when adding new items. All users will have access to this list. Ingredients should have a portuguese and english name, and units tied to them.

---

### Issue #66 — Pantry - Add Ingredient UI

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:42:06Z
- **Closed:** 2026-04-19T21:03:11Z
- **State:** CLOSED
- **Labels:** UI, Sprint 1
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Build the base "Add Pantry Item" form as described in User Story - Ingredient Dropdown, Quantity input + Unit label, and Date Picker

---

### Issue #67 — Pantry - Expiry Date selector improvements

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:44:25Z
- **Closed:** 2026-04-21T09:35:12Z
- **State:** CLOSED
- **Labels:** UI, Sprint 1
- **Assignees:** Isaac Santos
- **Milestone:** —

> Implement the Date Picker logic to disable/grey out past dates, and build the warning dialog/confirmation modal for expired items - Detailed in User story - Scenario 2

---

### Issue #68 — Pantry - Add Custom Ingredient

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:46:19Z
- **Closed:** 2026-04-21T13:40:48Z
- **State:** CLOSED
- **Labels:** UI, Sprint 1
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Build the "Add Custom Ingredient" UI that triggers when the "+" button is pressed - As described in User Story - Scenario 3. 
> Note: Be carefull to make sure the UI included all ingredient fields that other ingredients contain (english name, portuguese name, units, etc).

---

### Issue #69 — Pantry - Database API Connection

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:49:49Z
- **Closed:** 2026-04-20T21:30:31Z
- **State:** CLOSED
- **Labels:** Database, Sprint 1
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Create the logic to update database (needs to link user_id, ingredient_id, quantity, and expiration_date)
> 
> Build the API endpoint to fetch the master list of ingredients (to populate the frontend dropdown)
> 
> Build the API endpoint to POST a new item into the user's personal pantry
> 
> Build the API endpoint to POST a new, custom ingredient to the user's personal Ingredients table

---

### Issue #70 — Pantry - Implement Unit and Widget Tests

- **Author:** Miguel Rocha
- **Created:** 2026-04-16T16:52:48Z
- **Closed:** 2026-04-21T13:59:11Z
- **State:** CLOSED
- **Labels:** QA - Testing, MisterAI, Sprint 1
- **Assignees:** Isaac Santos
- **Milestone:** —

> Implement the acceptance tests described throught the multiple user story scenarios

---

### Issue #71 — Ingredients - Create Pantry fetch Method with sorting / filtering

- **Author:** Miguel Rocha
- **Created:** 2026-04-17T14:03:09Z
- **Closed:** 2026-04-28T09:26:40Z
- **State:** CLOSED
- **Labels:** Database, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> ### Create fetch method
> 
> Write the Flutter method to fetch the pantry items from Firestore for the currently logged-in user.
> 
> This method / task includes the process of creating the multiple required ingredient filter / sorting options.
> 
> ### Sorting: 
> 
> - [x] Name
> - [x] Expiry Date
> - [x] Addition Date
> 
> ### Filtering: 
> 
> - [x] Ingredient Name
> - [x] Category (Dairy, Meat...) - The ones used in the ingredient types - Issue #65 
> - [x] Expires in: 24hours, 48hours, 7 days, 14days
> - [x] Expired
> - [x] Without Expiration Date
> 
> Default should be as described in User Story, meaning, earliest to expire returned first. Items with no expiry date should be returned at the end - IF time-filter applied (like selecting expired in 24h). If user selects all dairies, the dairy items without expiry date should also be returned.

---

### Issue #72 — Ingredients - Logic - Create Freshness helper

- **Author:** Miguel Rocha
- **Created:** 2026-04-17T14:14:41Z
- **Closed:** 2026-04-26T16:43:49Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Create Freshness Utility
> 
> Create a helper class or extension method that calculates how close an ingredient is to expiring.
> 
> Take a 2 DateTimes as input: Addition Date and Expiry Date. 
> 
> Compare it against DateTime.now().
> 
> Return a completion percentage (double from 0.0 to 1.0) so the UI knows exactly how full the freshness color bar should be. Return -1 if expiry date does not exist.

---

### Issue #73 — Recipes - Database - Core Recipe Schema / Fetch Logic

- **Author:** Dalton Djoesman
- **Created:** 2026-04-17T14:19:23Z
- **Closed:** 2026-04-28T13:16:29Z
- **State:** CLOSED
- **Labels:** Database, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Part of Epic #106 
> 
> Load the DB with some recipes following the following schema: 
> - Title; 
> - Estimated Time; 
> - Total Portions;
> - Difficulty; 
> - Description
> - Ingredients List; 
> - Instructions List; 
> - Image
> 
> Add a flag / Id / Field to the schema - whatever seems best - to differentiate global from local recipes and in the future allow custom recipes by the user.
> Create the methods to fetch and write recipes. 
> 
> Acceptance criteria: 
> 
> - [ ] Database Populated; 
> - [ ] Custom Recipes can exist in database; 
> - [ ] Recipes can be fetched; 
> - [ ] Recipes can be written.

---

### Issue #74 — Recipes - Detailed Page

- **Author:** Dalton Djoesman
- **Created:** 2026-04-17T14:44:57Z
- **Closed:** 2026-05-12T22:59:47Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Part of Epic #106 
> 
> Creation of a recipe's page, where all the information about it is displayed. 
> ### Acceptance criteria: 
> The page shows:
> 
> - [x] Recipe's Image at the top
> - [x] Below Image, the recipe's name, difficulty rating, estimated time and portions
> - [x] Blow it, the page displays the description, Ingredients list as well as step by step instructions
> 
> Note: Display a "No image found" - or a default animated recipe image in case no image is available for the recipe

---

### Issue #75 — Ingredients - Build Freshness Progress Bar Widget

- **Author:** Miguel Rocha
- **Created:** 2026-04-17T16:01:53Z
- **Closed:** 2026-04-28T13:56:08Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Create a Flutter widget that visually represents the freshness of an item.
> 
> It should accept the FreshnessState and percentage (calculated by the utility function on #72 ) as parameters.
> 
> Draw a horizontal progress bar that is visually represents freshness state - either by partially filling a color split bar or creating a bar filled until percentage with the color the represents the freshness, as described in user story. To be visually tested and discussed.
> 
> If the state is notSet, hide the progress bar entirely and display the text: "Expiration date not set."

---

### Issue #76 — Ingredients - Build Ingredient Tile Widget

- **Author:** Miguel Rocha
- **Created:** 2026-04-17T16:05:55Z
- **Closed:** 2026-04-28T07:13:10Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Isaac Santos
- **Milestone:** —

> Create the individual card/list tile that will display a single ingredient.
> 
> It must accept an Ingredient object as a parameter, displaying it's name, quantity, expiry date, and freshness progress bar (developed on #75)

---

### Issue #77 — Ingredients - Complete Page

- **Author:** Miguel Rocha
- **Created:** 2026-04-17T16:10:34Z
- **Closed:** 2026-05-12T22:53:35Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Isaac Santos
- **Milestone:** —

> Create the main page that displays the user's pantry.
> 
> Use the api method to request list of items, and display them (each with its own tile widget)
> 
> Integrate the Dropdown/Sort selector at the top of the screen to allow users to dynamically change the list order / filters.
> 
> Implement a loading state (e.g., CircularProgressIndicator) while the initial data is fetching, and an empty state (e.g., "Your pantry is empty!") if the list returns nothing.

---

### Issue #78 — Ingredients - Testing

- **Author:** Miguel Rocha
- **Created:** 2026-04-18T08:58:05Z
- **Closed:** 2026-04-27T13:56:53Z
- **State:** CLOSED
- **Labels:** QA - Testing
- **Assignees:** —
- **Milestone:** —

> Considering the User Story and features developed, tests must be implemented to ensure functionality is correct. 
> Implement the following tests (at least): 
> 
> - [ ] Mock various additionDate and expiryDate combinations (e.g., Expiring tomorrow, expiring in 100 days, already expired, no expiry date).
> - [ ]  Ensure that the utility helper returns the exact correct percentage and the correct FreshnessState enum for main and edge scenarios.
> - [ ] Assert that the helper somehow handles already expired dates.

---

### Issue #85 — Pantry - Integration tests

- **Author:** Isaac Santos
- **Created:** 2026-04-21T13:53:25Z
- **Closed:** 2026-04-21T14:12:35Z
- **State:** CLOSED
- **Labels:** QA - Testing, MisterAI, Sprint 1
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Create the integration tests for the different new pantry features described in the user stories.

---

### Issue #90 — Test Push Notification Functionality

- **Author:** Miguel Rocha
- **Created:** 2026-04-22T14:17:17Z
- **Closed:** 2026-05-12T23:04:44Z
- **State:** CLOSED
- **Labels:** QA - Testing, Sprint 2
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> Due to lack of time in previous sprint, testing functionality for the push notifications feature was missing. Needs to be implemented asap.

---

### Issue #92 — Notifications — Core System Setup

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T11:12:49Z
- **Closed:** 2026-05-13T13:41:15Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> To send expiry alerts, the app will need the core notification functionality to work 
> This issue targets the creation of logic for base notifications for Android. 
> Note: If possible, try to lay the ground work for iOS, but focus on Android. 
> Acceptance criteria: 
> 
> - [ ] App can trigger basic local notifications; 
> - [ ] System supports expandable notifications so users can see detailed list of expired ingredients;
> - [ ] System prompts users for notification permission.
> 
> No UI improvements yet. Purely functional logic.

---

### Issue #93 — Notifications - Background Functionality

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T11:19:26Z
- **Closed:** 2026-05-13T13:41:02Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> App should warn users if ingredients are expiring even if app isn't open. There should be some background process that sends notifications if there are ingredients about to expire. 
> Note: Focus on Android implementation. iOS support should be added later.
> Acceptance Criteria:
> 
> - [x] Theres a background process that runs even if app closed; 
> - [x] Food expiry should be checked daily; 
> - [x] Immediate check should be triggered if app opened; 
> - [x] When user logs out, all background tasks stop.

---

### Issue #94 — Notifications - Expiry Calculation & Alert Logic

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T11:27:58Z
- **Closed:** 2026-05-12T23:59:41Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> Description:
> Implement the logic that fetches the user's pantry from DB, runs calculations to figure out expiring ingredients, and triggers notification.
> 
> Logic for how close an item is to expiring can be improved based on #72 . Might not need to be fully re-implemented. 
> 
> Acceptance Criteria:
> 
> - [ ] Correctly identifies user and fetches his pantry; 
> - [ ] Identical items expiring on the same day are grouped together - (e.g., "3x Apples" instead of "Apple" "Apple" "Apple").
> - [ ] Items are sorted - expiring tomorrow comes before expiring in 3 days, for example; 
> - [ ] Each notification has a maximum number of items - keeping UI clean.

---

### Issue #95 — Notifications - App Startup Permission

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T11:34:27Z
- **Closed:** 2026-05-13T13:41:45Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> Verify the permission prompt appears on app startup sequence, if it has not yet appeared in the past. 
> Make sure feature correctly works on android. iOS implementation / functionality assurance is to be added in the future. 
> If user grants permission, start the background scheduler to guarantee that notifications are triggered. 
> Acceptance Criteria:
> 
> - [ ] When user goes to the home screen, app prompts user for notification permission. 
> - [ ] On granting permission, background scheduler is started.

---

### Issue #96 — Notifications - Interactive

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T11:40:08Z
- **Closed:** 2026-05-13T13:40:57Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> When a user taps the notification, they shouldn't just be sent to the default homepage. Tapping the notification should take them directly to their Digital Pantry so they can take action immediately. The pantry should show expiring ingredients filtered with the same logic as the notification calculation, meaning: 
> If notifications are sent for items expiring in the next 48 hours, the pantry should be filtered to only show ingredients expiring in the next 48 hours. 
> 
> Acceptance Criteria:
> 
> - [ ] Tapping notification should route user to the Pantry tab; 
> - [ ] Pantry tab should have the correct filter applied automatically.

---

### Issue #97 — Notifications - iOS Support

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T11:51:50Z
- **Closed:** —
- **State:** OPEN
- **Labels:** Logic
- **Assignees:** —
- **Milestone:** —

> During our initial rollout of the Expiry Notification feature, we focused on Android. As a result, the current implementation has critical bugs that prevent notifications from firing on iOS, alongside missing platform configurations. This is also due to only of the developers having access to the iOS / Apple ecosystem.
> 
> This issue tracks fixing the entire notification user story for iOS system. 
> 
> ## Tasks & Implementation Details
> ### Fix Permission Gating (main.dart)
> 
> iOS background notifications are setup a bit different to Android. Make sure background tasks are also scheduled on iOS systems.
> 
> ### Configure Native Background Modes (Info.plist & Xcode)
> 
> Learn about BGTaskScheduler for iOS to correctly implement background fetches and processings. 
> 
> ### Fix Foreground Notifications (AppDelegate.swift)
> 
> Disable apple's foreground notification hiding system
> 
> ### iOS Notification UI Parity
> 
> Change iOS notification styling due to it only showing "small" notifications - non expandable ones.

---

### Issue #98 — Barcode - Scanner Screen & Camera Permissions

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T16:37:13Z
- **Closed:** 2026-05-13T13:40:31Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Miguel Lopes
- **Milestone:** —

> For users to be able to scan items, UI features need to be implement. 
> Before the camera opens, OS-level camera permissions need to be handled. If the user denies camera permissions, the app shouldn't crash, it should re-route users to the manual entry of ingredients. 
> 
> Acceptance Criteria
> 
> - [x] Tapping the Open Scanner button show trigger a camera permission request if it has not yet been previously granted; 
> - [x] If permission is permanently denied, display user-friendly dialog redirecting to OS settings or offering manual entry fallback; 
> - [ ] Inside camera, there should be an accessible button to manually add item, in case user isn't able to correctly read barcode. - might not be possible, needs to be verified

---

### Issue #99 — Barcode - External Product Lookup API

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T16:41:41Z
- **Closed:** 2026-05-12T23:32:23Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 2
- **Assignees:** Isaac Santos
- **Milestone:** —

> Once Barcode is scanned by the camera, it needs to be translated into actual product data by querying an API - Like OpenFoodFacts
> 
> Acceptance Criteria: 
> 
> - [ ] Implement API calls to a public product DB using the scanned barcode; 
> - [ ] Parse returned value to extract Product Name, Brand, Package Size and Image (if possible). Fill as many of the Ingredient values as possible. 
> - [ ] In case request times out, display "Connection Error"
> - [ ] In case API returns an error for product not found, display "Unrecognized Barcode" with an "Enter item Manually" Button.

---

### Issue #100 — Barcode - API to DB Ingredient Matching

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T16:45:04Z
- **Closed:** 2026-05-12T23:46:07Z
- **State:** CLOSED
- **Labels:** Database, Logic, Sprint 2
- **Assignees:** Isaac Santos
- **Milestone:** —

> External API has thousands of variations of items - 2 Different Brands of Milk, for example. 
> We need to match scanned external products to our DB standardized ingredients, so that the future recipe recommendation system works as expected. 
> This matching system should take into account the returned name by API and try to find the most similar one in our database. 
> Function returns none if no probable match is found. 
> 
> Acceptance criteria: 
> 
> - [ ] Create a helper function that takes the external API product name and matches it to our Database Available Ingredients

---

### Issue #102 — Recipes Sort Based on Pantry

- **Author:** Dalton Djoesman
- **Created:** 2026-04-26T18:00:46Z
- **Closed:** —
- **State:** OPEN
- **Labels:** Logic
- **Assignees:** —
- **Milestone:** —

> Display and suggest recipes sorted by the ingredients that the user currently have.

---

### Issue #103 — Barcode - Confirmation Card

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T19:07:19Z
- **Closed:** 2026-05-26T10:44:52Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Isaac Santos
- **Milestone:** —

> After a barcode is read and product is matched, display a confirmation card so the user can review and adjust the details before adding to the pantry.
> 
> Fields displayed:
> - Ingredient name
> - Brand
> - Package size
> - Number of units
> - Expiry date (pre-filled with suggestion)
> 
> Notes: 
> - "Add to Pantry" button, disabled until a valid expiry date is set
> - Dismiss button to clear the result and scan again

---

### Issue #104 — Barcode - Expiry Date Selector

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T19:11:44Z
- **Closed:** 2026-05-13T13:40:47Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Miguel Lopes
- **Milestone:** —

> Build the expiry date selection sheet shown when the product does not include an expiry date.
> Re-use calendar date selector that is implemented for the manual addition of ingredients. Just make sure the following criteria are matched:
> 
> Acceptance Criteria: 
> 
> - [ ] Quick-select options: 1 week, 2 weeks, 1 month, 3 months, 6 months
> - [ ] A suggested default pre-selected
> - [ ] Option to pick a fully custom date via a calendar picker
> - [ ] Warning shown if the user picks a date in the past

---

### Issue #105 — Barcode - Save Item to Pantry

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T19:13:53Z
- **Closed:** 2026-05-13T13:40:42Z
- **State:** CLOSED
- **Labels:** Database, Sprint 2
- **Assignees:** Miguel Lopes
- **Milestone:** —

> Implement the needed logic to save the item scanned by the user, after user's confirmation of details.
> 
> Acceptance criteria:
> - If the user selected more than 1 unit, add that many separate entries
> - Shows a success message after the item is added
> - Shows an error message if saving fails, without losing the filled-in form
> - Item is actually added to users pantry

---

### Issue #106 — Smart Recipe Engine & Discovery

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T19:36:37Z
- **Closed:** 2026-05-27T17:17:17Z
- **State:** CLOSED
- **Labels:** Epic
- **Assignees:** —
- **Milestone:** —

> ### Description
> This epic tracks the existence of the "Recipes" feature within the app. The goal is to provide users with a database of recipes, recommend meals based on their expiring pantry ingredients to reduce waste, and allow them to view nutritional data and rate meals.
> 
> ### Associated User Stories
> #63 - Recipe Recommendation based on Ingredients
> #59 - Viewing Nutritional Information of a Meal
> #58 - Recipe Rating System
> #107 - Recipe Browsing
> 
> ### Key Functionality
> - [ ] Core Recipe Database Schema and fetching logic
> - [ ] Recipe Details UI (Image, Instructions, Time, Difficulty, Rating)
> - [ ] Recommendation Engine (Sorting algorithms based on pantry overlap)
> - [ ] Recommendation Engine - Allow user to stop being recommended specific recipes
> - [ ] Nutritional Data Toggle (Per Serving vs. Total Meal).
> - [ ] Sharing feature.

---

### Issue #107 — Recipe Browsing

- **Author:** Miguel Rocha
- **Created:** 2026-04-26T20:31:52Z
- **Closed:** 2026-05-27T17:05:53Z
- **State:** CLOSED
- **Labels:** User Story
- **Assignees:** —
- **Milestone:** —

> ## Statement: 
> As a home cook, I want to browse a catalog of recipes and view their step-by-step instructions and ingredients. Each recipe should show how many people it is for, as I usually host parties and can't calculate total amounts properly! 
> 
> ## Business Value: 
> This is one of the core features of the app, as we envision the app as a kitchen management hub. The ability to view recipes, as well as add personalized custom ones is a must.
> 
> ## Assumptions / Dependencies
> - Depends on it being possible to load 2 lists of recipes (main app database) and custom one.
> 
> ## Scenario 1: Browsing and Viewing a Recipe (Normal)
> 
> ### **Feature:** 
> The user browses the available recipes and taps on one to see exactly how to cook it, how long it takes, and how many people it is for.
> 
> ### **UI Mockup:**
> - **Catalog View:** A grid or list of recipe cards showing the recipe's image, title, and estimated time.
> - **Details View:** A clean page displaying the image at the top. Below it, the Title, Total Portions, Estimated Time, and Difficulty. Followed by a list of Ingredients and a list of steps to follow.
> 
> ### **Acceptance Tests:** 
> **Given** the user is on the Recipes tab of the app
> **When** they tap on a recipe card
> **Then** the app displays the recipe's detailed view
> 
> **Edge case** - If there is no available image for the recipe, display a "no image found" recipe
> 
> ## Scenario 2: Creating a Custom Personal Recipe (Exceptional)
> ### **Feature:**
> The user has a family recipe that isn't in the app's default database. They want to type it in manually so it can be recommended to them by the smart engine later.
> 
> ### **UI Mockup:**
> A form with inputs for: Recipe Name, Image (optional photo upload), Estimated Time, Total Portions, Difficulty, Ingredients and Instructions.
> 
> ### **Acceptance Tests:**
> **Given** the user is on the "Recipes" tab
> **When** they tap the floating action button (or "+" icon) to add a recipe
> **Then** the system opens the "Create Custom Recipe" form.
> **Given** the user is filling out the custom recipe form
> **When** they attempt to save without providing a Title, Portions, or at least one Ingredient
> **Then** the system prevents saving and highlights the required fields.
> **Given** the user fills out all required fields (including portions) and taps "Save"
> **When** the database write completes
> **Then** the system saves the recipe to the database, flags it as belonging to that specific user, and redirects the user to their newly created Recipe Details screen.

---

### Issue #108 — Recipes - Build Recipe Card Widget

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T08:33:42Z
- **Closed:** 2026-05-27T16:20:20Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Part of epic #106 
> Create the individual Flutter widget that represents a recipe. This component will be utilized inside the Recipe's browsing page, as well as future recommendation carousels and calendar pages. 
> 
> Acceptance Criteria:
> 
> - [ ] The widget accepts a Recipe data object (or required individual fields) as parameters.
> - [ ] It displays the recipe's image, title, estimated time and portions
> - [ ] Edge Case: If the image URL is null or fails to load, show a "no image found" placeholder graphic or default image.
> - [ ] It includes an onTap callback/gesture detector so the parent screen can handle routing the user to the Recipe Details page when the card is pressed.

---

### Issue #109 — Recipes - Catalog View

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T08:40:06Z
- **Closed:** 2026-05-12T23:08:35Z
- **State:** CLOSED
- **Labels:** UI, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Part of epic #106 
> Build the main recipe's page where users can browse multiple available recipes, making use of the previously built Recipe card widget. Users in this page can click recipe's to view more details about them.  
> 
> Acceptance Criteria:
> - [x] Display a grid or list of recipe cards
> - [x] Each card must show the recipe's image, title, and estimated time
> - [x] Tapping on any recipe card successfully navigates the user to the Recipe Details Screen

---

### Issue #110 — Recipes - Custom Recipe Form

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T08:48:22Z
- **Closed:** 2026-05-12T23:12:41Z
- **State:** CLOSED
- **Labels:** UI, Logic, Sprint 2
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Part of Epic #106
> 
> Build the form that allows users to create their own personal recipes into the app. Verify the needed structure based on Issue #73, and modify the recipe addition logic if needed. 
> 
> Acceptance Criteria:
> - [ ] Form includes inputs for: Recipe Name, Image (optional photo upload/URL), Estimated Time, Total Portions, Difficulty dropdown, Description, Ingredients and Instructions
> - [ ] Implement form validation: Highlight required fields and prevent saving if Title, Portions, or at least one Ingredient is missing.
> - [ ] On tapping "Save" with valid data, trigger the database write.
> - [ ] Show a loading state during the database write, and upon success, redirect the user directly to their newly created Recipe Details screen.
> - [ ] Custom recipes should then also be loaded on catalog view #109

---

### Issue #112 — Recipe's Nutrition - Nutritional Information Verification

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T14:11:44Z
- **Closed:** 2026-05-26T11:50:37Z
- **State:** CLOSED
- **Labels:** Database, Sprint 3
- **Assignees:** Miguel Lopes
- **Milestone:** —

> Part of epic #106 
> To display nutritional data, our DB must support it, and our backend needs to verify its existence when a recipe is loaded.
> 
> Acceptance Criteria:
> - [ ] Verify main database includes Calories, Protein, Carbohydrates, Fat, Sugar, and Fiber for the recipe's stored.
> - [ ] If the data does not exists at runtime, ensure the recipe object passes a null nutrition state to the frontend to trigger error handling.

---

### Issue #113 — Recipe's Nutrition - Nutritional Information Panel

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T14:15:30Z
- **Closed:** 2026-04-27T14:22:33Z
- **State:** CLOSED
- **Labels:** UI
- **Assignees:** —
- **Milestone:** —

> Design the UI panel for the Recipe Detailed page so that it displays the macros, along with a toggle that lets users swap between a per-serving value and a total value. Dynamically calculate sum of all servings. 
> 
> 
> Acceptance Criteria:
> - [ ] Build the Nutritional Information panel, ensuring it displays all core metrics;
> - [ ] Build the toggle;

---

### Issue #114 — Recipe's Nutrition - Macros Panel

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T14:25:38Z
- **Closed:** 2026-05-27T17:11:55Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Miguel Lopes
- **Milestone:** —

> Part of epic #106 
> Upgrade the design of the recipe's detailed page so that is displays the recipe's macros, alongside a toggle so that users can see the macros per-portion, or for the entire meal. It should adapt information (multiply or divide) based on the type of info of DB.
> 
> Acceptance Criteria:
> - [ ] Build the nutritional panel UI; 
> - [ ] Ensure nutritional panel displays the core metrics: Calories, Protein, Carbohydrates, Fat, Sugar, and Fiber.
> - [ ] Implement a "Per Serving / Total Meal" toggle switch.

---

### Issue #115 — Recipe's Nutrition - Manual Input

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T14:28:51Z
- **Closed:** 2026-05-27T17:11:28Z
- **State:** CLOSED
- **Labels:** UI, Database, Sprint 3
- **Assignees:** Miguel Lopes
- **Milestone:** —

> Part of epic #106 
> When users create their own recipes the user should be allowed to add nutritional values to the recipe
> 
> Acceptance Criteria:
> - [ ] If the recipe's nutrition data is null, hide the standard macro panel and display the text: "Nutritional information is currently unavailable for this recipe."
> - [ ] Display an "Add Macros" button that opens a simple input dialog/modal for the user to type in any macros that he sees fit.
> - [ ] Upon saving, update the DB.
> - [ ] When displaying user-inputted calories on the Recipe Details screen, show a clear warning reminding values were added by user. 
> - [ ] The "add custom recipe form" #110 should also be updated to allow directly adding Nutritional Macros.

---

### Issue #116 — Recipe's Ratings - Update Schema

- **Author:** Miguel Rocha
- **Created:** 2026-04-27T14:55:57Z
- **Closed:** 2026-05-27T17:10:07Z
- **State:** CLOSED
- **Labels:** Database, Sprint 3
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> Part of epic #106 
> Make sure that the Database is properly designed and updated so that users can add their personal reviews to each recipe. This reviews will be star based (so, numbers in DB) and should be private, meaning a User's rating of a recipe should not appear to any other user.
> 
> 
> Acceptance Criteria:
> - [ ] Update Firestore to allow private ratings; 
> - [ ] Implement a repository method to update or insert recipe ratings;
> - [ ] Implement a repository method to fetch a user's rating for a recipe.

---

### Issue #132 — Pantry - Expired Items Banner and Actions

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T09:15:48Z
- **Closed:** 2026-05-20T16:20:38Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Miguel Rocha
- **Milestone:** —

> To help users quickly identify and manage food waste, we need to add a clear visual indicator at the top of the pantry when there are items expired. This banner will give users 2 actions to review (which applies an "expired" filter) or bulk-delete these items.
> 
> Acceptance Criteria:
> 
> - [ ] If the user's pantry contains 1 or more expired items, display a red banner at the top of the Pantry page.
> - [ ] If there are no expired items, the banner should be completely hidden.
> - [ ] The banner must include a "Check them" option. When clicked, it should automatically apply the "Expired" filter to the Pantry list view.
> - [ ] The banner must include a "Remove all" option. When clicked, it should show a confirmation dialog (e.g., "Are you sure you want to remove all expired items?").
> - [ ] Upon confirmation of "Remove all", trigger the bulk-deletion logic and update the UI accordingly.

---

### Issue #133 — Pantry - Item Removal

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T09:20:37Z
- **Closed:** 2026-05-20T16:20:38Z
- **State:** CLOSED
- **Labels:** Database, Logic, Sprint 3
- **Assignees:** Miguel Rocha
- **Milestone:** —

> To support the removal features  we need to implement the backend logic for deleting items from the user's digital pantry.
> 
> Acceptance Criteria:
> 
> - [ ] Implement a database method to delete a single ingredient from the user's digital pantry based on its ID.
> - [ ] Implement a database method to perform a bulk deletion of multiple ingredients (specifically filtering and removing all items flagged as "expired").
> - [ ] Ensure that when items are successfully deleted from the database, the local state is updated immediately so the items disappear from the screen without requiring a page refresh.

---

### Issue #134 — Pantry - Remove Ingredient

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T09:27:58Z
- **Closed:** 2026-05-20T16:20:37Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Miguel Rocha
- **Milestone:** —

> Users need the ability to remove individual items from their pantry.  
> 
> Acceptance Criteria:
> - [ ] Use the method created on #133 to remove a singular ingredient from pantry - this should be done via a red button on the ingredient page
> - [ ] Implement error handling to display a user-friendly message (e.g., a Snackbar) if the deletion fails due to network issues or if the item no longer exists.

---

### Issue #135 — Calendar - DB Logic

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T09:52:49Z
- **Closed:** 2026-05-27T17:06:39Z
- **State:** CLOSED
- **Labels:** Database, Logic, Sprint 3
- **Assignees:** Isaac Santos
- **Milestone:** —

> Implement the backend infrastructure and methods to save, fetch, and remove scheduled meals associated with a user and a specific date.
> 
> Acceptance Criteria:
> - [ ] Make the schema for scheduled meals (needs to link user_id, recipe_id, scheduled_date and meal_type).
> - [ ] Implement a db method to fetch all scheduled meals for a given user on a day
> - [ ] Implement a repository method to schedule or unschedule a recipe from a date.
> 
> Note: meal_type being breakfast, lunch, afternoon snack, or dinner

---

### Issue #136 — Calendar - Full Month View and Day-Specific details

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T09:58:37Z
- **Closed:** 2026-05-27T17:08:57Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Isaac Santos
- **Milestone:** —

> Description:
> Build the main Calendar screen a full-month view. The calendar should use simple visual indicators (dots) to notify the user. Tapping on any day will expand a detailed view below the calendar.
> 
> Acceptance Criteria:
> - [ ] Implement a full-month calendar widget.
> - [ ] Query the database to display a blue dot below any date that has at least one recipe scheduled.
> - [ ] Query the database to display a red dot below any date that has at least one pantry ingredient expiring.
> - [ ] Ensure that when a user taps a specific day, a details section expands below the calendar widget. It should, by default, show today's details
> - [ ] The details section must list all specific recipes scheduled for the selected date. It should use the recipe card widget #108, which can be clickable to open detailed recipe card.
> - [ ] The details section must list all specific ingredients expiring on the selected date.
> - [ ] If a selected day has no scheduled meals and no expiring ingredients, display a clean empty state message (e.g., "Nothing planned or expiring").
> - [ ] Include a "Schedule Recipe" button within this details panel so users can easily add a meal to the currently selected day.
> - [ ] Should be similar to a 2x2 grid with meal and recipe below. If none planned, leave an add button the size of the recipe card

---

### Issue #137 — Calendar - Schedule Meal Form

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:03:56Z
- **Closed:** 2026-05-27T17:16:04Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Isaac Santos
- **Milestone:** —

> When a user taps on a specific day in the calendar, in the details section, there is a button to add a meal (breakfast, lunch...). It should open a form to attach a recipe.
> 
> Acceptance Criteria:
> - [ ] Include a search bar or basic filter so users can easily find the recipe they want to cook.
> - [ ] Include a "Schedule" or "Confirm" button that triggers the backend save logic.

---

### Issue #138 — Grocery List - Generation Form

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:28:48Z
- **Closed:** —
- **State:** OPEN
- **Labels:** UI, Sprint 3
- **Assignees:** —
- **Milestone:** —

> Build the UI that will allow the user to generate the smart grocery meal. This involves the timeframe selector and handling the edge case where the user hasn't scheduled any meals yet.
> 
> Acceptance Criteria:
> - [ ] When the "Generate Shopping List" button on the Calendar page is tapped, open a form to select the timeframe (Options: 1 week, 2 weeks, 1 month, or a custom selected date).
> - [ ] If the calendar has no recipes scheduled for the selected timeframe, display an alert popup: "Your calendar is empty! Please schedule some meals first to generate a smart grocery list."
> 
> Note: The custom selected date needs to be in the future.

---

### Issue #139 — Grocery List - Missing Ingredient Calculation

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:31:05Z
- **Closed:** —
- **State:** OPEN
- **Labels:** Logic, Sprint 3
- **Assignees:** —
- **Milestone:** —

> This is the core engine of the smart grocery list feature. The app needs to calculate exactly what the user needs to buy by comparing the ingredients required for their scheduled meals against what they already have in their digital pantry. For now, keep it "dumb", meaning, don't worry about the expiration date of current items in pantry vs the date item will be used in recipe.
> 
> Acceptance Criteria:
> - [ ] Implement a helper function that fetches all scheduled recipes for the selected timeframe.
> - [ ] Sum up all the required ingredients across these scheduled recipes (handling unit conversions if necessary).
> - [ ] Fetch the user's current Digital Pantry inventory.
> - [ ] Subtract the pantry inventory quantities from the required recipe quantities.
> - [ ] Return a final list containing only the missing ingredients and the exact quantities needed. (Items with sufficient stock in the pantry should be completely excluded).

---

### Issue #140 — Grocery List - UI with everything user needs to buy

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:33:11Z
- **Closed:** —
- **State:** OPEN
- **Labels:** UI, Sprint 3
- **Assignees:** —
- **Milestone:** —

> Once the smart calculation logic finishes, the user needs a clean, actionable checklist to use at the supermarket.
> 
> Acceptance Criteria:
> - [ ] Build a new screen or modal to display the generated Smart Grocery List.
> - [ ] Display the missing ingredients as a list of tiles containing the ingredient name and required quantity to buy.
> - [ ] Add a checkbox next to each item so the user can cross them off as they shop in real-time.
> - [ ] Include a "Clear List" or "Add checked items to Pantry" button that opens a confirmation screen where user can change quantities of each and every item.

---

### Issue #141 — Recipe's User Rating - UI

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:46:21Z
- **Closed:** 2026-05-27T17:10:38Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> Users need a visual interface on the Recipe Details page to submit their feedback. This involves a standard 5-star rating widget.
> Acceptance Criteria:
> - [ ] Add an interactive 5-star rating widget to the Recipe Details screen.
> - [ ] Ensure tapping a star visually updates the widget to reflect the selected rating (e.g., tapping the 4th star highlights stars 1 through 4).
> - [ ] If the user selects a 1-star rating, immediately trigger an alert dialog/modal asking: "Would you like to remove this recipe from your account?"
> - [ ] The 1-star dialog must have "Yes, remove it" and "No, just rate 1 star" options.
> 
> 
> Note: Removing from account means giving it a 0 rating (Which the user can not do). The recipe's page should not show any recipe (on whichever filter) where the user has given it a 0 star rating.

---

### Issue #142 — Recipe's User Rating - Database Schema

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:48:05Z
- **Closed:** 2026-05-27T17:10:25Z
- **State:** CLOSED
- **Labels:** Database, Sprint 3
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> The database needs a structured way to store which users rated which recipes, the exact star value.
> 
> Acceptance Criteria:
> 
> - [ ] Define the Firestore schema for storing ratings (must link user_id, recipe_id, and rating_value).
> - [ ] Implement a repository method to insert or update a user's star rating for a specific recipe.

---

### Issue #143 — Recipe's User Rating - Update Recipe's Page to blacklist 0 star recipe's

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:50:12Z
- **Closed:** 2026-05-27T17:10:53Z
- **State:** CLOSED
- **Labels:** UI, Database, Sprint 3
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> Storing the 0-star blacklist flag is only useful if the app actually respects it. The recipe fetching and recommendation logic must be updated to filter out blacklisted meals.
> 
> Acceptance Criteria:
> - [ ] Update the main recipe catalog fetch logic to cross-reference the user's blacklist.
> - [ ] Update the Smart Recipe Engine (the feature that suggests recipes based on expiring ingredients) to strictly filter out any blacklisted recipes
> - [ ] Ensure that blacklisted recipes do not appear in any carousels or suggestions, even if the user has the exact expiring ingredients needed to cook them.

---

### Issue #144 — Recipe's User Rating

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T10:54:15Z
- **Closed:** 2026-05-27T17:11:06Z
- **State:** CLOSED
- **Labels:** UI, Database, Sprint 3
- **Assignees:** Gustavo Bastos
- **Milestone:** —

> A user may permanently remove a recipe from his account but might want to check it again in the future for any reason. At the bottom of the recipe's page there should be a button saying "Check removed recipe's" that refreshes page and only shows recipes which user removed. A "back arrow" should appear allowing user to go back.

---

### Issue #145 — Recipe's Sort - Page Sorting Options

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T11:01:36Z
- **Closed:** 2026-05-20T16:20:14Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> To help users easily find what they want to cook, the main recipe's page needs a sorting mechanism. This will allow them to view recipes alphabetically, by their personal ratings, or by using the smart recommendation.
> 
> Acceptance Criteria:
> - [ ] Add a sorting toggle to the top of the Recipe Catalog page.
> - [ ] Include three sorting options: "Alphabetical", "My Ratings", and "Ingredients (Smart)".
> - [ ] When "My Ratings" is selected, sort the recipes by the user's star rating (highest to lowest).
> - [ ] When "Available Ingredients (Smart)" is selected, display a small loading indicator while the algorithm calculates the best matches, then update the grid/list.
> - [ ] Use alphabetical as a tie-break for other 2 methods.

---

### Issue #146 — Recipe's Sort - Logic For Smart Algorihtm

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T11:03:30Z
- **Closed:** 2026-05-20T16:19:16Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 3
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> This is the core engine for smart recipe recommendation. The app needs to calculate which recipes are best suited for the user right now by comparing the recipe's required ingredients against the user's digital pantry, prioritizing items that are about to expire.
> 
> Acceptance Criteria:
> 
> - [ ] Implement a scoring algorithm that awards points to recipes based on pantry overlap.
> - [ ] Heavily weight/prioritize recipes that require ingredients from the pantry that are expiring within the next 3 days.
> - [ ] Use the number of missing ingredients as a secondary sorting factor (recipes with the fewest missing ingredients appear higher).

---

### Issue #147 — Recipe's Sort - Alphabetical and Rating Sort

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T11:04:58Z
- **Closed:** 2026-05-27T17:07:06Z
- **State:** CLOSED
- **Labels:** Logic, Sprint 3
- **Assignees:** Dalton Djoesman
- **Milestone:** —

> Implement the standard repository methods for sorting the recipe catalog so the UI has accurate data to display when the user is not using the Smart Engine.
> 
> Acceptance Criteria:
> - [ ] Implement a repository method to return the recipe catalog strictly ordered alphabetically by the recipe title (A-Z).
> - [ ] Sort the recipe catalog based on those user ratings in descending order (5 stars down to unrated).
> - [ ] Ensure that within the same rating tier (e.g., all 4-star recipes), the items are sorted alphabetically.

---

### Issue #151 — Merge search tab with barcode tab

- **Author:** Isaac Santos
- **Created:** 2026-05-20T14:45:12Z
- **Closed:** 2026-05-26T10:44:52Z
- **State:** CLOSED
- **Labels:** UI, Logic, Sprint 3
- **Assignees:** Isaac Santos
- **Milestone:** —

> Merge the barcode tab with the existing search tab.
> 
> Fields displayed:
> - Read Barcode
> - Add item manually
> - Add custom item

---

### Issue #155 — Enhance UI and UX for the last release of the app

- **Author:** Isaac Santos
- **Created:** 2026-05-26T09:00:37Z
- **Closed:** 2026-05-26T11:46:44Z
- **State:** CLOSED
- **Labels:** UI, Sprint 3
- **Assignees:** Dalton Djoesman, Miguel Lopes
- **Milestone:** —

> Delivering a strong first impression for the final release requires a cohesive visual identity and an intuitive user experience. The app's visual assets and global styling must be unified and polished without compromising existing functionality or future code maintainability.
> 
> Acceptance Criteria:
> 
> - [ ] Implement a custom launcher icon and a native splash screen to establish a professional brand identity upon app startup.
> - [ ] Refactor the global theme and color schema into a centralized configuration to ensure consistent visual components and simplify future style updates.
> - [ ] Reorganize and standardize screen layouts (e.g., consistent padding, alignment, and spacing) to enhance visual hierarchy and overall ease of use.
> - [ ] Verify that all UI updates are seamlessly integrated; conduct regression testing to ensure zero disruptions to existing feature functionalities or user workflows.

---

## Pull Requests

### PR #28 — set-up done

- **Author:** Dalton Djoesman
- **Created:** 2026-03-14T11:01:23Z
- **Closed:** 2026-03-14T12:59:33Z
- **Merged:** 2026-03-14T12:59:33Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/prot-setUp` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-03-14T12:58:38Z)
- **Commits (1):**
  - `3918359` set-up done — Dalton Djoesman (2026-03-14T10:47:02Z)

> Closes #27

---

### PR #30 — configuration of flutterfire_cli done

- **Author:** Dalton Djoesman
- **Created:** 2026-03-15T10:18:25Z
- **Closed:** 2026-03-15T13:13:07Z
- **Merged:** 2026-03-15T13:13:07Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/prot-database` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (3):**
  - `1cd524b` configuration of flutterfire_cli done — Dalton Djoesman (2026-03-14T11:48:10Z)
  - `7fc8d26` android key updated — Dalton Djoesman (2026-03-15T11:32:34Z)
  - `2ccc2e8` security improvement — Dalton Djoesman (2026-03-15T12:46:04Z)

> Closes #22

---

### PR #31 — Feat/prot bar code scanner component

- **Author:** Isaac Santos
- **Created:** 2026-03-15T11:53:31Z
- **Closed:** 2026-03-16T16:51:07Z
- **Merged:** 2026-03-16T16:51:07Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/prot-barCodeScannerComponent` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Dalton Djoesman (COMMENTED, 2026-03-15T16:23:06Z); Isaac Santos (COMMENTED, 2026-03-15T17:45:25Z)
- **Commits (8):**
  - `24c616a` created the basic scanner — Isaac Santos (2026-03-15T10:24:19Z)
  - `44e161a` added bar code reader and not the component can actually grab the bar… — Isaac Santos (2026-03-15T10:42:26Z)
  - `1ed5e3f` the compoenent is fetching the information correctly, the only thing … — Isaac Santos (2026-03-15T10:57:23Z)
  - `beb1e5a` sadly not all items have their names and brand in the api, however, I… — Isaac Santos (2026-03-15T11:06:12Z)
  - `b9263b6` Merge branch 'feat/prototypeDelivery' into feat/prot-barCodeScannerCo… — Isaac Santos (2026-03-15T16:22:48Z)
  - `39b3b33` added the camera permission to follow the review — Isaac Santos (2026-03-15T16:30:40Z)
  - `7ccee88` refactored into using the open food fact package instead of the api — Isaac Santos (2026-03-15T17:45:00Z)
  - `942c129` added fields for when the name or brand arent found in the api. for n… — Isaac Santos (2026-03-15T17:59:55Z)

> Closes #21

---

### PR #33 — Feat/prot save ingredient component

- **Author:** Dalton Djoesman
- **Created:** 2026-03-17T11:14:00Z
- **Closed:** 2026-03-17T12:21:52Z
- **Merged:** 2026-03-17T12:21:51Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/prot-saveIngredientComponent` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (COMMENTED, 2026-03-17T11:55:46Z); Isaac Santos (COMMENTED, 2026-03-17T11:56:21Z); Isaac Santos (APPROVED, 2026-03-17T12:10:03Z); Dalton Djoesman (COMMENTED, 2026-03-17T12:21:59Z)
- **Commits (4):**
  - `38e3ff2` expiring date picking implementation — Dalton Djoesman (2026-03-16T21:16:15Z)
  - `41687cb` feat(search): predefined opitions — Dalton Djoesman (2026-03-16T21:23:48Z)
  - `fe6ae3a` feat(search): find item by typing implemented — Dalton Djoesman (2026-03-16T21:31:27Z)
  - `3cde9f5` predefinied food for the data base done — Dalton Djoesman (2026-03-17T10:54:23Z)

> Closes #29

---

### PR #34 — Calendar Page Prototype Implemented

- **Author:** Miguel Rocha
- **Created:** 2026-03-18T14:29:43Z
- **Closed:** 2026-03-18T15:14:01Z
- **Merged:** 2026-03-18T15:14:01Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/prototype-CalendarPage` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (3):**
  - `d473cb3` Calendar page skeleton implemented — Miguel Rocha (2026-03-17T12:15:16Z)
  - `9373612` Merge branch 'feat/prototypeDelivery' into feat/prototype-CalendarPage — Isaac Santos (2026-03-18T14:36:03Z)
  - `d0130c5` Fixed conflicts and re-added calendar page — Miguel Rocha (2026-03-18T14:51:25Z)

> Closes #32 
> Added calendar icon to navigation menu and basic calendar page

---

### PR #40 — Feat/prototype auth page

- **Author:** Gustavo Bastos
- **Created:** 2026-03-18T17:24:06Z
- **Closed:** 2026-03-20T09:12:40Z
- **Merged:** 2026-03-20T09:12:40Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/prototype-auth-page` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (5):**
  - `27620b8`  auth-page integrated in the app with database associated — Gustavo Bastos (2026-03-18T15:53:41Z)
  - `328f5f4` rename folder to smart_byte-2 — Gustavo Bastos (2026-03-18T15:56:53Z)
  - `3d703d7` smart-byte-2 was renamed to smart_byte — Gustavo Bastos (2026-03-18T16:27:03Z)
  - `fdf46cf` merge auth-page merged with current app — Gustavo Bastos (2026-03-18T16:32:43Z)
  - `ec6c16d` delete auth-page folder — Gustavo Bastos (2026-03-18T17:26:47Z)

> closes #23

---

### PR #41 — Feat/prot pantry

- **Author:** Dalton Djoesman
- **Created:** 2026-03-30T14:32:47Z
- **Closed:** 2026-03-30T18:32:05Z
- **Merged:** 2026-03-30T18:32:05Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/prot-pantry` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Dalton Djoesman, Miguel Lopes
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-03-30T18:31:57Z)
- **Commits (8):**
  - `9629dde` slop pantry — Miguel Lopes (2026-03-18T14:30:52Z)
  - `cf2c935` slop pantry2 — Miguel Lopes (2026-03-18T14:31:09Z)
  - `cd46bb6` slop mas tirei a sombra — Miguel Lopes (2026-03-19T22:20:51Z)
  - `99d2e9f` setup firebase + deps — Dalton Djoesman (2026-03-30T14:27:19Z)
  - `ceda553` add auth + add-food flows — Dalton Djoesman (2026-03-30T14:27:33Z)
  - `7b7b265` add pantry tab with expiry progress bar — Dalton Djoesman (2026-03-30T14:27:46Z)
  - `11f5850` chore: stop tracking google-services.json — Dalton Djoesman (2026-03-30T14:30:07Z)
  - `564e0e1` merge conflict solved — Dalton Djoesman (2026-03-30T14:46:32Z)

> Closes: #1 , #72

---

### PR #42 — Feat/prot recipes

- **Author:** Isaac Santos
- **Created:** 2026-03-30T19:21:29Z
- **Closed:** 2026-04-01T23:41:28Z
- **Merged:** 2026-04-01T23:41:28Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/prot-recipes` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Dalton Djoesman (COMMENTED, 2026-04-01T23:41:06Z)
- **Commits (7):**
  - `1f1fe55` made a recipes tab but its only initial and the recipes lead to links… — Isaac Santos (2026-03-18T17:30:22Z)
  - `4c010a3` fixed the overflowing recipes card — Isaac Santos (2026-03-20T11:55:24Z)
  - `696d56f` Merge branch 'feat/prototypeDelivery' of github.com:LEIC-ES-2025-26-2… — Isaac Santos (2026-03-25T15:30:17Z)
  - `cca46f0` fixed the overflow problem for real — Isaac Santos (2026-03-30T19:01:25Z)
  - `27d56c4` Merge branch 'feat/prototypeDelivery' of github.com:LEIC-ES-2025-26-2… — Isaac Santos (2026-03-30T19:03:18Z)
  - `401bee8` merger well — Isaac Santos (2026-03-30T19:08:13Z)
  - `e650b25` fixed bar problem and phone bar problem. — Isaac Santos (2026-03-30T19:15:57Z)

> Closes #35 
> Finished the recipes tab and implemented the whole api usage and search for recipes. The recipes card, however, do not open recipes pages but opens links to a website with the step by step and recipe itself.

---

### PR #43 — Feat/verify account

- **Author:** Gustavo Bastos
- **Created:** 2026-04-02T11:00:23Z
- **Closed:** 2026-04-02T14:18:21Z
- **Merged:** 2026-04-02T14:18:21Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/verifyAccount` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Gustavo Bastos
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Dalton Djoesman (COMMENTED, 2026-04-02T14:15:33Z)
- **Commits (3):**
  - `08738df`  Email Verification suported by firebase done — Gustavo Bastos (2026-04-02T10:45:39Z)
  - `abf0569`  adding a few forgotten files such like gitignore — Gustavo Bastos (2026-04-02T10:47:51Z)
  - `321e532` Merge remote-tracking branch 'origin/feat/prototypeDelivery' into fea… — Dalton Djoesman (2026-04-02T14:06:28Z)

> Closes #45 
> When the user signs in, he is forced to verify his email before entering the app.

---

### PR #46 — Database Loading Script + CSV with ingredient types

- **Author:** Miguel Rocha
- **Created:** 2026-04-02T14:39:05Z
- **Closed:** 2026-04-05T22:03:59Z
- **Merged:** 2026-04-05T22:03:59Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/prot-DatabaseLoading` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (3):**
  - `e7694fa` Database Loading Script + CSV with ingredient types — Miguel Rocha (2026-04-02T14:25:13Z)
  - `1bc3230` added some files to git ignore — Dalton Djoesman (2026-04-05T22:00:52Z)
  - `4ad2933` merge conflict solved — Dalton Djoesman (2026-04-05T22:03:20Z)

> Branch has a commit that includes the new Ingredient Types (Meat, fish, Dairy, etc), as well as ingredients (Cow beef, Por beef, Chicken beef, Milk, etc). It also includes a script that can be used to load Firebase after team review.
> 
> Closes #36

---

### PR #48 — Test/prot tests

- **Author:** Isaac Santos
- **Created:** 2026-04-03T12:38:41Z
- **Closed:** 2026-04-06T21:57:36Z
- **Merged:** 2026-04-06T21:57:36Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `test/prot-tests` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Dalton Djoesman (COMMENTED, 2026-04-05T21:52:29Z); Isaac Santos (COMMENTED, 2026-04-05T22:41:53Z)
- **Commits (8):**
  - `5ba06f0` test: add test dependencies (integration_test, mockito, build_runner) — Isaac Santos (2026-04-02T20:01:07Z)
  - `1aac25b` refactor: configure main and edamam service for testability — Isaac Santos (2026-04-02T20:01:07Z)
  - `42820f5` test: add unit tests for PantryItem and Recipe models — Isaac Santos (2026-04-02T20:01:08Z)
  - `a117550` test: add integration test for EdamamService with HTTP mocks — Isaac Santos (2026-04-02T20:01:08Z)
  - `61cf3a5` test: remove default boilerplate widget test — Isaac Santos (2026-04-02T20:01:08Z)
  - `ccaae69` test: add advanced E2E acceptance tests for application flows — Isaac Santos (2026-04-02T20:01:09Z)
  - `f59b09a` rotated edamam keys and hid them in .env — Isaac Santos (2026-04-05T13:33:56Z)
  - `320d91c` updated the old account and hid it in the .env — Isaac Santos (2026-04-06T21:45:00Z)

> Closes #47 
> Added tests for all major mechanics of the prototype.

---

### PR #50 — Readme

- **Author:** Dalton Djoesman
- **Created:** 2026-04-04T10:19:07Z
- **Closed:** 2026-04-05T21:16:24Z
- **Merged:** 2026-04-05T21:16:24Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `readme` → `feat/prototypeDelivery`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-05T21:16:18Z)
- **Commits (11):**
  - `00872a9` vision, features & assumptions, logical and physical architecture done — Dalton Djoesman (2026-04-02T14:01:50Z)
  - `cf4537e` Merge remote-tracking branch 'origin/feat/prototypeDelivery' into readme — Dalton Djoesman (2026-04-02T14:20:21Z)
  - `87f5237` chore: stop tracking google-services.json — Dalton Djoesman (2026-04-02T14:45:37Z)
  - `b52379b` images uml — Dalton Djoesman (2026-04-02T15:05:56Z)
  - `e3a1038` fix bar — Dalton Djoesman (2026-04-02T15:08:29Z)
  - `b312b60` sprint 0 restrospective — Dalton Djoesman (2026-04-04T09:49:56Z)
  - `5bc6f5e` uml-domain added — Dalton Djoesman (2026-04-04T09:50:35Z)
  - `7f76ac9` prototype phtos — Dalton Djoesman (2026-04-04T10:06:07Z)
  - `5ad0ecc` added  two more prints — Dalton Djoesman (2026-04-04T10:17:12Z)
  - `40fc33b` bold — Dalton Djoesman (2026-04-04T10:18:11Z)
  - `e5f792c` small fixes — Dalton Djoesman (2026-04-04T10:28:26Z)

> Closes #49

---

### PR #51 — Feat/prototype delivery

- **Author:** Dalton Djoesman
- **Created:** 2026-04-07T07:52:13Z
- **Closed:** 2026-04-07T20:09:12Z
- **Merged:** 2026-04-07T20:09:12Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/prototypeDelivery` → `main`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (88):**
  - `3918359` set-up done — Dalton Djoesman (2026-03-14T10:47:02Z)
  - `1cd524b` configuration of flutterfire_cli done — Dalton Djoesman (2026-03-14T11:48:10Z)
  - `9e8d149` Merge pull request #28 from LEIC-ES-2025-26-2LEIC13/feat/prot-setUp — Isaac Santos (2026-03-14T12:59:33Z)
  - `24c616a` created the basic scanner — Isaac Santos (2026-03-15T10:24:19Z)
  - `44e161a` added bar code reader and not the component can actually grab the bar… — Isaac Santos (2026-03-15T10:42:26Z)
  - `1ed5e3f` the compoenent is fetching the information correctly, the only thing … — Isaac Santos (2026-03-15T10:57:23Z)
  - `beb1e5a` sadly not all items have their names and brand in the api, however, I… — Isaac Santos (2026-03-15T11:06:12Z)
  - `7fc8d26` android key updated — Dalton Djoesman (2026-03-15T11:32:34Z)
  - `2ccc2e8` security improvement — Dalton Djoesman (2026-03-15T12:46:04Z)
  - `7ad2eec` Merge pull request #30 from LEIC-ES-2025-26-2LEIC13/feat/prot-database — Isaac Santos (2026-03-15T13:13:06Z)
  - `b9263b6` Merge branch 'feat/prototypeDelivery' into feat/prot-barCodeScannerCo… — Isaac Santos (2026-03-15T16:22:48Z)
  - `39b3b33` added the camera permission to follow the review — Isaac Santos (2026-03-15T16:30:40Z)
  - `7ccee88` refactored into using the open food fact package instead of the api — Isaac Santos (2026-03-15T17:45:00Z)
  - `942c129` added fields for when the name or brand arent found in the api. for n… — Isaac Santos (2026-03-15T17:59:55Z)
  - `c8c48ca` Merge pull request #31 from LEIC-ES-2025-26-2LEIC13/feat/prot-barCode… — Dalton Djoesman (2026-03-16T16:51:07Z)
  - `38e3ff2` expiring date picking implementation — Dalton Djoesman (2026-03-16T21:16:15Z)
  - `41687cb` feat(search): predefined opitions — Dalton Djoesman (2026-03-16T21:23:48Z)
  - `fe6ae3a` feat(search): find item by typing implemented — Dalton Djoesman (2026-03-16T21:31:27Z)
  - `3cde9f5` predefinied food for the data base done — Dalton Djoesman (2026-03-17T10:54:23Z)
  - `d473cb3` Calendar page skeleton implemented — Miguel Rocha (2026-03-17T12:15:16Z)
  - `501f279` Merge pull request #33 from LEIC-ES-2025-26-2LEIC13/feat/prot-saveIng… — Isaac Santos (2026-03-17T12:21:51Z)
  - `9629dde` slop pantry — Miguel Lopes (2026-03-18T14:30:52Z)
  - `cf2c935` slop pantry2 — Miguel Lopes (2026-03-18T14:31:09Z)
  - `9373612` Merge branch 'feat/prototypeDelivery' into feat/prototype-CalendarPage — Isaac Santos (2026-03-18T14:36:03Z)
  - `d0130c5` Fixed conflicts and re-added calendar page — Miguel Rocha (2026-03-18T14:51:25Z)
  - `6dee40a` Merge pull request #34 from LEIC-ES-2025-26-2LEIC13/feat/prototype-Ca… — Isaac Santos (2026-03-18T15:14:01Z)
  - `27620b8`  auth-page integrated in the app with database associated — Gustavo Bastos (2026-03-18T15:53:41Z)
  - `328f5f4` rename folder to smart_byte-2 — Gustavo Bastos (2026-03-18T15:56:53Z)
  - `3d703d7` smart-byte-2 was renamed to smart_byte — Gustavo Bastos (2026-03-18T16:27:03Z)
  - `fdf46cf` merge auth-page merged with current app — Gustavo Bastos (2026-03-18T16:32:43Z)
  - `ec6c16d` delete auth-page folder — Gustavo Bastos (2026-03-18T17:26:47Z)
  - `1f1fe55` made a recipes tab but its only initial and the recipes lead to links… — Isaac Santos (2026-03-18T17:30:22Z)
  - `cd46bb6` slop mas tirei a sombra — Miguel Lopes (2026-03-19T22:20:51Z)
  - `47aea84` Merge pull request #40 from LEIC-ES-2025-26-2LEIC13/feat/prototype-au… — Dalton Djoesman (2026-03-20T09:12:40Z)
  - `4c010a3` fixed the overflowing recipes card — Isaac Santos (2026-03-20T11:55:24Z)
  - `8f0602b` added safe check for firebase — Isaac Santos (2026-03-25T14:57:23Z)
  - `696d56f` Merge branch 'feat/prototypeDelivery' of github.com:LEIC-ES-2025-26-2… — Isaac Santos (2026-03-25T15:30:17Z)
  - `9e84231` read me update — Dalton Djoesman (2026-03-27T15:17:26Z)
  - `99d2e9f` setup firebase + deps — Dalton Djoesman (2026-03-30T14:27:19Z)
  - `ceda553` add auth + add-food flows — Dalton Djoesman (2026-03-30T14:27:33Z)
  - `7b7b265` add pantry tab with expiry progress bar — Dalton Djoesman (2026-03-30T14:27:46Z)
  - `11f5850` chore: stop tracking google-services.json — Dalton Djoesman (2026-03-30T14:30:07Z)
  - `564e0e1` merge conflict solved — Dalton Djoesman (2026-03-30T14:46:32Z)
  - `4db3f5d` Merge pull request #41 from LEIC-ES-2025-26-2LEIC13/feat/prot-pantry — Isaac Santos (2026-03-30T18:32:04Z)
  - `cca46f0` fixed the overflow problem for real — Isaac Santos (2026-03-30T19:01:25Z)
  - `27d56c4` Merge branch 'feat/prototypeDelivery' of github.com:LEIC-ES-2025-26-2… — Isaac Santos (2026-03-30T19:03:18Z)
  - `401bee8` merger well — Isaac Santos (2026-03-30T19:08:13Z)
  - `e650b25` fixed bar problem and phone bar problem. — Isaac Santos (2026-03-30T19:15:57Z)
  - `6741dfe` Merge branch 'feat/prototypeDelivery' of github.com:LEIC-ES-2025-26-2… — Dalton Djoesman (2026-04-01T22:03:08Z)
  - `540fcc2` Merge pull request #42 from LEIC-ES-2025-26-2LEIC13/feat/prot-recipes — Dalton Djoesman (2026-04-01T23:41:28Z)
  - `08738df`  Email Verification suported by firebase done — Gustavo Bastos (2026-04-02T10:45:39Z)
  - `abf0569`  adding a few forgotten files such like gitignore — Gustavo Bastos (2026-04-02T10:47:51Z)
  - `00872a9` vision, features & assumptions, logical and physical architecture done — Dalton Djoesman (2026-04-02T14:01:50Z)
  - `321e532` Merge remote-tracking branch 'origin/feat/prototypeDelivery' into fea… — Dalton Djoesman (2026-04-02T14:06:28Z)
  - `8046310` Merge pull request #43 from LEIC-ES-2025-26-2LEIC13/feat/verifyAccount — Dalton Djoesman (2026-04-02T14:18:20Z)
  - `cf4537e` Merge remote-tracking branch 'origin/feat/prototypeDelivery' into readme — Dalton Djoesman (2026-04-02T14:20:21Z)
  - `e7694fa` Database Loading Script + CSV with ingredient types — Miguel Rocha (2026-04-02T14:25:13Z)
  - `87f5237` chore: stop tracking google-services.json — Dalton Djoesman (2026-04-02T14:45:37Z)
  - `b52379b` images uml — Dalton Djoesman (2026-04-02T15:05:56Z)
  - `e3a1038` fix bar — Dalton Djoesman (2026-04-02T15:08:29Z)
  - `5ba06f0` test: add test dependencies (integration_test, mockito, build_runner) — Isaac Santos (2026-04-02T20:01:07Z)
  - `1aac25b` refactor: configure main and edamam service for testability — Isaac Santos (2026-04-02T20:01:07Z)
  - `42820f5` test: add unit tests for PantryItem and Recipe models — Isaac Santos (2026-04-02T20:01:08Z)
  - `a117550` test: add integration test for EdamamService with HTTP mocks — Isaac Santos (2026-04-02T20:01:08Z)
  - `61cf3a5` test: remove default boilerplate widget test — Isaac Santos (2026-04-02T20:01:08Z)
  - `ccaae69` test: add advanced E2E acceptance tests for application flows — Isaac Santos (2026-04-02T20:01:09Z)
  - `b312b60` sprint 0 restrospective — Dalton Djoesman (2026-04-04T09:49:56Z)
  - `5bc6f5e` uml-domain added — Dalton Djoesman (2026-04-04T09:50:35Z)
  - `7f76ac9` prototype phtos — Dalton Djoesman (2026-04-04T10:06:07Z)
  - `5ad0ecc` added  two more prints — Dalton Djoesman (2026-04-04T10:17:12Z)
  - `40fc33b` bold — Dalton Djoesman (2026-04-04T10:18:11Z)
  - `e5f792c` small fixes — Dalton Djoesman (2026-04-04T10:28:26Z)
  - `f59b09a` rotated edamam keys and hid them in .env — Isaac Santos (2026-04-05T13:33:56Z)
  - `cbbebef` Merge pull request #50 from LEIC-ES-2025-26-2LEIC13/readme — Isaac Santos (2026-04-05T21:16:24Z)
  - `1bc3230` added some files to git ignore — Dalton Djoesman (2026-04-05T22:00:52Z)
  - `4ad2933` merge conflict solved — Dalton Djoesman (2026-04-05T22:03:20Z)
  - `9ee9071` Merge pull request #46 from LEIC-ES-2025-26-2LEIC13/feat/prot-Databas… — Dalton Djoesman (2026-04-05T22:03:59Z)
  - `320d91c` updated the old account and hid it in the .env — Isaac Santos (2026-04-06T21:45:00Z)
  - `45fb307` Merge pull request #48 from LEIC-ES-2025-26-2LEIC13/test/prot-tests — Dalton Djoesman (2026-04-06T21:57:36Z)
  - `c49cb96` added ci and tests — Isaac Santos (2026-04-07T08:19:53Z)
  - `c7ae947` fix(ci): move GitHub Actions directory to repo root and set working-d… — Isaac Santos (2026-04-07T08:26:57Z)
  - `aaa617a` fix: run integration test on all branches — Isaac Santos (2026-04-07T08:31:55Z)
  - `74ade5b` fix(macos): add network entitlements to allow Firebase in tests — Isaac Santos (2026-04-07T08:50:16Z)
  - `eca3902` fix: updated the ci — Isaac Santos (2026-04-07T09:27:32Z)
  - `a42dedd` ci: inject google-services.json for android emulator — Isaac Santos (2026-04-07T09:38:51Z)
  - `d570ebb` fix — Isaac Santos (2026-04-07T09:59:49Z)
  - `656b6b8` ci: run integration tests only on main branch — Isaac Santos (2026-04-07T10:13:31Z)
  - `e00189b` readme refinement — Dalton Djoesman (2026-04-07T20:06:11Z)

> Closes #25

---

### PR #55 — fix: patch simple_barcode_scanner for iOS SceneDelegate crash

- **Author:** Miguel Rocha
- **Created:** 2026-04-15T13:43:56Z
- **Closed:** 2026-04-15T14:09:41Z
- **Merged:** 2026-04-15T14:09:41Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `fix/ios-setup-1` → `main`
- **Labels:** bug
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman
- **Reviews:** —
- **Commits (1):**
  - `25300d7` fix: patch simple_barcode_scanner for iOS SceneDelegate crash — Miguel Rocha (2026-04-12T10:57:34Z)

> Simple_barcode_scanner version was causing crashes. Apparently, it is a known issue with this version. 
> Hardcoded past version that is compatible. 
> Closes #54

---

### PR #79 — Feat/ingredient type

- **Author:** Dalton Djoesman
- **Created:** 2026-04-18T16:13:38Z
- **Closed:** 2026-04-18T18:05:04Z
- **Merged:** 2026-04-18T18:05:04Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/ingredient_type` → `main`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-18T16:48:24Z)
- **Commits (7):**
  - `942c036` feat(catalog): add ingredient_types shelf-life defaults and upload field — Dalton Djoesman (2026-04-18T16:07:54Z)
  - `7674e5d` feat(catalog): add IngredientType model and catalog service with CSV … — Dalton Djoesman (2026-04-18T16:08:52Z)
  - `80254fe` feat(add): switch manual add to ingredient_types and use catalog expi… — Dalton Djoesman (2026-04-18T16:09:24Z)
  - `57952d7` feat(scan): match barcode products to IngredientType only and drop pr… — Dalton Djoesman (2026-04-18T16:10:38Z)
  - `78058f3` fix(pantry): store IngredientType foods and improve pantry loading/st… — Dalton Djoesman (2026-04-18T16:11:22Z)
  - `9216068` chore(firebase): allow authenticated read of ingredient_types and tags — Dalton Djoesman (2026-04-18T16:12:31Z)
  - `f30eeed` fix(widget-test): grant contents read and pin Flutter for widget tests — Dalton Djoesman (2026-04-18T16:27:14Z)

> Closes: #65

---

### PR #80 — Sprint 1 Required Documentation

- **Author:** Miguel Rocha
- **Created:** 2026-04-18T18:30:52Z
- **Closed:** 2026-04-19T17:22:03Z
- **Merged:** 2026-04-19T17:22:03Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `docs/Sprint1` → `main`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Isaac Santos, Gustavo Bastos, Miguel Lopes
- **Reviews:** —
- **Commits (2):**
  - `2db5f0b` Developed the Changelog and Sprint Retrospective Documentation — Miguel Rocha (2026-04-18T17:55:08Z)
  - `bbed513` How to setup development environment documentation — Miguel Rocha (2026-04-18T18:24:58Z)

> In this PR is most of the required documentation for Sprint 1: 
> How to setup the Development Environment Setup; 
> Sprint 1 Retrospective; 
> CHANGELOG file.

---

### PR #81 — Feat/add pantry UI

- **Author:** Dalton Djoesman
- **Created:** 2026-04-19T17:17:25Z
- **Closed:** 2026-04-19T21:03:10Z
- **Merged:** 2026-04-19T21:03:10Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/addPantryUI` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-19T20:59:44Z)
- **Commits (5):**
  - `c4f161a` feat(add): add optional amount to manual flow and hide tag — Dalton Djoesman (2026-04-19T17:15:02Z)
  - `e2030c3` feat(pantry): persist optional amount for ingredientType foods — Dalton Djoesman (2026-04-19T17:15:28Z)
  - `4a6fba7` fix(scan): unify add UI and await add callback — Dalton Djoesman (2026-04-19T17:16:09Z)
  - `b90ff68` feat(pantry): show item amount and hide category tags — Dalton Djoesman (2026-04-19T17:16:33Z)
  - `57a5fc8` Merge remote-tracking branch 'origin/main' into feat/addPantryUI — Dalton Djoesman (2026-04-19T17:24:58Z)

> Closes: #66

---

### PR #82 — Feat/data base api connection

- **Author:** Dalton Djoesman
- **Created:** 2026-04-19T20:44:49Z
- **Closed:** 2026-04-20T21:30:30Z
- **Merged:** 2026-04-20T21:30:30Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/dataBaseApiConnection` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (10):**
  - `c4f161a` feat(add): add optional amount to manual flow and hide tag — Dalton Djoesman (2026-04-19T17:15:02Z)
  - `e2030c3` feat(pantry): persist optional amount for ingredientType foods — Dalton Djoesman (2026-04-19T17:15:28Z)
  - `4a6fba7` fix(scan): unify add UI and await add callback — Dalton Djoesman (2026-04-19T17:16:09Z)
  - `b90ff68` feat(pantry): show item amount and hide category tags — Dalton Djoesman (2026-04-19T17:16:33Z)
  - `57a5fc8` Merge remote-tracking branch 'origin/main' into feat/addPantryUI — Dalton Djoesman (2026-04-19T17:24:58Z)
  - `67683dd` feat(models): tags, ordem do catálogo e validação de nomes duplicados — Dalton Djoesman (2026-04-19T20:37:05Z)
  - `7d3c104` chore(assets): incluir tags.csv no bundle da app — Dalton Djoesman (2026-04-19T20:37:22Z)
  - `44e1daf` feat(services): catálogo de tags/unidades e criação de tipos personal… — Dalton Djoesman (2026-04-19T20:37:54Z)
  - `9c9c028` chore(firebase): regras explícitas para pantry/custom e projeto default — Dalton Djoesman (2026-04-19T20:39:06Z)
  - `a3dbf03` feat(ui): ligacao entre ingrediente personalizado e pesquisador — Dalton Djoesman (2026-04-19T20:39:57Z)

> Closes: #69 #68 
> 
> This PR adds support for user-owned “custom” ingredient definitions that are not written to the global ingredient_types collection. They are stored under users/{userId}/custom_ingredient_types/{docId}, visible only to that user, and merged into the Search tab catalog for selection and pantry flows.

---

### PR #83 — Feat/expiry pantry selector

- **Author:** Isaac Santos
- **Created:** 2026-04-19T21:04:31Z
- **Closed:** 2026-04-21T09:35:11Z
- **Merged:** 2026-04-21T09:35:11Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/expiryPantrySelector` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman
- **Reviews:** —
- **Commits (8):**
  - `74d9229` feat: allow past dates in expiry picker and add warning — Isaac Santos (2026-04-19T20:11:54Z)
  - `b5e1833` feat: add confirmation modal for expired items in add form — Isaac Santos (2026-04-19T20:11:56Z)
  - `2dcaa1d` feat: automatically tag expired items with 'Expired' in Firestore — Isaac Santos (2026-04-19T20:11:58Z)
  - `98de016` test: add integration test for expired item scenario — Isaac Santos (2026-04-19T20:12:00Z)
  - `5c2c8ec` chore: update pubspec.lock — Isaac Santos (2026-04-19T20:12:12Z)
  - `c332bd4` test: fix auth flow in expired_item_test — Isaac Santos (2026-04-19T20:13:21Z)
  - `9b61c79` removed test — Isaac Santos (2026-04-19T20:58:28Z)
  - `c9a6a77` chore: align pubspec.lock with main — Dalton Djoesman (2026-04-21T09:32:40Z)

> Closes #67

---

### PR #84 — Feat/expiring food notification

- **Author:** Gustavo Bastos
- **Created:** 2026-04-21T13:43:26Z
- **Closed:** 2026-04-21T14:33:22Z
- **Merged:** 2026-04-21T14:33:22Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/ExpiringFoodNotification` → `main`
- **Labels:** —
- **Assignees:** Gustavo Bastos
- **Milestone:** —
- **Reviewers requested:** Miguel Rocha
- **Reviews:** Isaac Santos (APPROVED, 2026-04-21T14:17:07Z)
- **Commits (12):**
  - `0e0dc44` local_notification_service created and flutter_local_notifications pa… — Gustavo Bastos (2026-04-13T08:12:33Z)
  - `bf609dc` smart_byte/android/app/src/main/AndroidManifest.xml and smart_byte/io… — Gustavo Bastos (2026-04-13T08:18:46Z)
  - `95edc66` bugFix, enable desugaring for older android versions receive notifica… — Gustavo Bastos (2026-04-13T09:01:41Z)
  - `f7cc1ad` Basic Notification System Working fine (on android at least) — Gustavo Bastos (2026-04-13T10:40:15Z)
  - `1259747` Simple BackgroundService working fine with simple notifications — Gustavo Bastos (2026-04-15T14:20:07Z)
  - `5a2060d` expiring food notification working fine and on background — Gustavo Bastos (2026-04-20T09:32:16Z)
  - `43b7ea9` End of first version — Gustavo Bastos (2026-04-21T12:32:15Z)
  - `005ba8e` Expiring Food Notification Merged — Gustavo Bastos (2026-04-21T13:32:39Z)
  - `f0484a8`  fix gitignore — Gustavo Bastos (2026-04-21T13:49:54Z)
  - `bf9c899` fix — Gustavo Bastos (2026-04-21T14:13:04Z)
  - `8fe5d4e`  fix 2 — Gustavo Bastos (2026-04-21T14:14:39Z)
  - `c58efde`  new comflicts solved — Gustavo Bastos (2026-04-21T14:26:17Z)

> Closes #8 #92  #95 #93
> This branch implemented two services (LocalNotificationService and BackgroundService). Their use in this case is to schedule a notification every 15 min (more or less) with the current (up to 7) items closest to their expiration day.

---

### PR #86 — Test/integration test pantry

- **Author:** Dalton Djoesman
- **Created:** 2026-04-21T13:54:18Z
- **Closed:** 2026-04-21T14:12:34Z
- **Merged:** 2026-04-21T14:12:34Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `test/integrationTestPantry` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-21T14:12:21Z)
- **Commits (3):**
  - `dbdfb01` test(sortIngredients): done — Dalton Djoesman (2026-04-21T13:28:39Z)
  - `8733b68` test(sortIngredients): done — Dalton Djoesman (2026-04-21T13:46:14Z)
  - `ef70e56` test(addCustomIngredient): done — Dalton Djoesman (2026-04-21T13:51:34Z)

> Closes: #85 
> Integration tests for the sort ingredients by expiring date and to add custom ingredients to the pantry

---

### PR #87 — Added unit tests for pantry

- **Author:** Isaac Santos
- **Created:** 2026-04-21T13:57:03Z
- **Closed:** 2026-04-21T13:59:10Z
- **Merged:** 2026-04-21T13:59:10Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `test/pantryWidgetUnitTest` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman
- **Reviews:** —
- **Commits (1):**
  - `67c0b2b` added unit tests for pantry — Isaac Santos (2026-04-21T13:34:48Z)

> Closes #70

---

### PR #88 — Docs/sprint1 - Survey Documentation

- **Author:** Miguel Rocha
- **Created:** 2026-04-21T22:47:59Z
- **Closed:** 2026-04-22T08:44:40Z
- **Merged:** 2026-04-22T08:44:40Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `docs/Sprint1` → `main`
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Gustavo Bastos, Miguel Lopes
- **Reviews:** Isaac Santos (APPROVED, 2026-04-22T08:44:29Z)
- **Commits (2):**
  - `d3c279a` Survey Documentation and Results — Miguel Rocha (2026-04-21T22:38:38Z)
  - `2ee6777` Improve Analyses — Miguel Rocha (2026-04-21T22:46:34Z)

> Added the updated survey answers.

---

### PR #89 — Fix app not opening in ios

- **Author:** Miguel Rocha
- **Created:** 2026-04-22T14:11:04Z
- **Closed:** 2026-04-22T14:11:24Z
- **Merged:** 2026-04-22T14:11:24Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `fix/ios-appcrash1` → `main`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (1):**
  - `1b460e2` Fix app not opening in ios — Miguel Rocha (2026-04-22T14:09:43Z)

> *(no description)*

---

### PR #91 — Feat/pantry filtering

- **Author:** Dalton Djoesman
- **Created:** 2026-04-24T10:59:31Z
- **Closed:** 2026-04-28T09:26:39Z
- **Merged:** 2026-04-28T09:26:39Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/pantryFiltering` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-28T09:26:12Z)
- **Commits (4):**
  - `3c10555` feat(pantry): show category label for each item — Dalton Djoesman (2026-04-24T10:41:25Z)
  - `3bd342a` feat(pantry): add filters by category and expiry — Dalton Djoesman (2026-04-24T10:47:55Z)
  - `d1130a0` feat(pantry): normalize legacy pantry docs (tag_id, expiryDate) — Dalton Djoesman (2026-04-24T10:53:59Z)
  - `1d0bb9b` merge conflict done — Dalton Djoesman (2026-04-28T09:06:57Z)

> Closes: #71 
> Added Pantry filtering by ingredient name, category (tag), and expiry status (24h, 48h, 7 days, 14 days, expired, no expiry).
> Displayed a human‑readable category label (from tag_id) on Pantry items (card + details sheet).
> Implemented best-effort normalization for legacy pantry documents to populate missing tag_id and/or expiryDate.

---

### PR #101 — feat(barProgress): ui improvement

- **Author:** Dalton Djoesman
- **Created:** 2026-04-26T17:13:01Z
- **Closed:** 2026-04-28T13:56:07Z
- **Merged:** 2026-04-28T13:56:07Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/ingredientProgressBar` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-28T13:55:56Z)
- **Commits (4):**
  - `41fc1e8` feat(barProgress): ui improvement — Dalton Djoesman (2026-04-26T17:12:17Z)
  - `8859131` merge conflict done — Dalton Djoesman (2026-04-28T09:09:39Z)
  - `5ef2f48` mege conflict solved — Dalton Djoesman (2026-04-28T09:46:54Z)
  - `955ec28` merge commit solved — Dalton Djoesman (2026-04-28T09:48:41Z)

> Closes: #75 
> Bar Progress UI improvement

---

### PR #111 — improved layout and unified things into ingredient.dart and ingredient card

- **Author:** Isaac Santos
- **Created:** 2026-04-27T12:24:32Z
- **Closed:** 2026-04-28T07:13:09Z
- **Merged:** 2026-04-28T07:13:09Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/ingredientTile` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Dalton Djoesman (APPROVED, 2026-04-28T07:09:43Z)
- **Commits (2):**
  - `cc91ef5` improved layout and unified things into ingredient.dart and ingredien… — Isaac Santos (2026-04-27T12:23:23Z)
  - `5ea78f2` .gitignore update — Dalton Djoesman (2026-04-28T07:12:46Z)

> Closes #76

---

### PR #117 — Feat/recipies database

- **Author:** Dalton Djoesman
- **Created:** 2026-04-28T07:14:27Z
- **Closed:** 2026-04-28T13:16:28Z
- **Merged:** 2026-04-28T13:16:28Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/recipiesDatabase` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-04-28T08:39:54Z); Isaac Santos (APPROVED, 2026-04-28T13:16:15Z)
- **Commits (10):**
  - `274cd14` Add recipes seed data and Admin SDK upload script — Dalton Djoesman (2026-04-26T17:55:01Z)
  - `5ee73e0` Allow authenticated read of recipes catalog — Dalton Djoesman (2026-04-26T17:55:14Z)
  - `4e1f3b9` Add Firestore-backed Recipe model and RecipesService — Dalton Djoesman (2026-04-26T17:55:20Z)
  - `48765ea` Update recipes screen to list/search Firestore recipes — Dalton Djoesman (2026-04-26T17:55:31Z)
  - `a3b8d73` Add seed integrity test for recipe ingredientTypeIds — Dalton Djoesman (2026-04-26T17:56:41Z)
  - `40cd60b` Remove Edamam integration and update recipe tests — Dalton Djoesman (2026-04-26T17:56:52Z)
  - `6058564` Ignore service account keys and node artifacts — Dalton Djoesman (2026-04-26T17:56:59Z)
  - `80ed119` merge conflict solved — Dalton Djoesman (2026-04-28T07:17:47Z)
  - `625bb92` test(recipiesDatabase): done — Dalton Djoesman (2026-04-28T08:49:44Z)
  - `95757b6` refactor(integration-test): done — Dalton Djoesman (2026-04-28T09:41:53Z)

> Closes: #73 
> Recipes data base creation

---

### PR #118 — Refactor/ingredients page

- **Author:** Isaac Santos
- **Created:** 2026-04-28T13:54:25Z
- **Closed:** 2026-05-12T22:53:34Z
- **Merged:** 2026-05-12T22:53:34Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `refactor/ingredientsPage` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Miguel Rocha, Miguel Rocha
- **Reviews:** —
- **Commits (4):**
  - `b902e22` first imprvement to ui — Isaac Santos (2026-04-28T13:37:16Z)
  - `a95e6b0` fixed overflow — Isaac Santos (2026-04-28T13:45:32Z)
  - `9f8c076` Merge branch 'main' into refactor/ingredientsPage — Isaac Santos (2026-04-28T13:57:40Z)
  - `045d928` fixed merge error — Isaac Santos (2026-04-28T14:02:55Z)

> Closes #77

---

### PR #119 — Feat/recipes page

- **Author:** Dalton Djoesman
- **Created:** 2026-04-29T11:21:44Z
- **Closed:** 2026-05-12T22:59:46Z
- **Merged:** 2026-05-12T22:59:46Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/recipesPage` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Isaac Santos, Miguel Rocha, Miguel Rocha
- **Reviews:** —
- **Commits (8):**
  - `2837549` feat(recipes): recipes page done — Dalton Djoesman (2026-04-29T11:04:38Z)
  - `dbf9961` feat(recipes): add structured ingredients with amounts — Dalton Djoesman (2026-04-29T11:19:59Z)
  - `5be1b03` feat(recipes): show ingredient quantities in recipe details — Dalton Djoesman (2026-04-29T11:20:07Z)
  - `83aef1c` chore(recipes): upload structured ingredients to Firestore — Dalton Djoesman (2026-04-29T11:20:15Z)
  - `90af642` chore(recipes): add ingredient amounts to seed — Dalton Djoesman (2026-04-29T11:20:22Z)
  - `1dafac3` test(recipes): update tests for structured ingredients — Dalton Djoesman (2026-04-29T11:20:32Z)
  - `faa7e80` test(recipes): add widget and integration tests for recipe flow — Dalton Djoesman (2026-05-10T14:54:26Z)
  - `b0fe2c9` Merge main into feat/recipesPage — Dalton Djoesman (2026-05-10T14:57:54Z)

> Closes: #74 , #108
> Creation of the recipes page

---

### PR #120 — opens permission settings

- **Author:** Miguel Lopes
- **Created:** 2026-05-07T01:12:39Z
- **Closed:** 2026-05-12T20:12:45Z
- **Merged:** 2026-05-12T20:12:45Z
- **Merged by:** Miguel Lopes
- **State:** MERGED
- **Branch:** `feat/camara_permission_settings` → `main`
- **Labels:** —
- **Assignees:** Miguel Lopes
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (1):**
  - `14c1b08` opens permission settings — Miguel Lopes (2026-05-04T21:54:36Z)

> *(no description)*

---

### PR #121 — notifiction test done

- **Author:** Gustavo Bastos
- **Created:** 2026-05-09T09:57:15Z
- **Closed:** 2026-05-12T23:04:43Z
- **Merged:** 2026-05-12T23:04:43Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/NotificationTesting` → `main`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** Miguel Rocha
- **Reviews:** —
- **Commits (1):**
  - `4ba1ad4` notifiction test done — Gustavo Bastos (2026-04-28T22:12:41Z)

> closes #90 
> Summary: 
> Adds end-to-end coverage for the expiring food notification system through a mix of unit and integration tests. 
> 
> Details:
> * Added unit tests to verify core notification grouping, formatting logic, and plugin delegation.
> * Added on-device integration tests to validate Firebase interactions, auth guards, and background scheduling.
> * Refactored notifyExpiringFoods and LocalNotificationService to accept optional injected dependencies for easier mocking.

---

### PR #122 — Feat/recipes catalog

- **Author:** Dalton Djoesman
- **Created:** 2026-05-10T15:29:06Z
- **Closed:** 2026-05-12T23:08:34Z
- **Merged:** 2026-05-12T23:08:34Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/recipesCatalog` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Miguel Rocha
- **Reviews:** —
- **Commits (9):**
  - `2837549` feat(recipes): recipes page done — Dalton Djoesman (2026-04-29T11:04:38Z)
  - `dbf9961` feat(recipes): add structured ingredients with amounts — Dalton Djoesman (2026-04-29T11:19:59Z)
  - `5be1b03` feat(recipes): show ingredient quantities in recipe details — Dalton Djoesman (2026-04-29T11:20:07Z)
  - `83aef1c` chore(recipes): upload structured ingredients to Firestore — Dalton Djoesman (2026-04-29T11:20:15Z)
  - `90af642` chore(recipes): add ingredient amounts to seed — Dalton Djoesman (2026-04-29T11:20:22Z)
  - `1dafac3` test(recipes): update tests for structured ingredients — Dalton Djoesman (2026-04-29T11:20:32Z)
  - `faa7e80` test(recipes): add widget and integration tests for recipe flow — Dalton Djoesman (2026-05-10T14:54:26Z)
  - `b0fe2c9` Merge main into feat/recipesPage — Dalton Djoesman (2026-05-10T14:57:54Z)
  - `4667366` feat(catalog-ui): improvement — Dalton Djoesman (2026-05-10T15:28:25Z)

> Closes: #109 
> Catalog UI improvement

---

### PR #123 — Feat/custom recipes

- **Author:** Dalton Djoesman
- **Created:** 2026-05-10T16:28:15Z
- **Closed:** 2026-05-12T23:12:40Z
- **Merged:** 2026-05-12T23:12:40Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/customRecipes` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Miguel Rocha
- **Reviews:** —
- **Commits (14):**
  - `2837549` feat(recipes): recipes page done — Dalton Djoesman (2026-04-29T11:04:38Z)
  - `dbf9961` feat(recipes): add structured ingredients with amounts — Dalton Djoesman (2026-04-29T11:19:59Z)
  - `5be1b03` feat(recipes): show ingredient quantities in recipe details — Dalton Djoesman (2026-04-29T11:20:07Z)
  - `83aef1c` chore(recipes): upload structured ingredients to Firestore — Dalton Djoesman (2026-04-29T11:20:15Z)
  - `90af642` chore(recipes): add ingredient amounts to seed — Dalton Djoesman (2026-04-29T11:20:22Z)
  - `1dafac3` test(recipes): update tests for structured ingredients — Dalton Djoesman (2026-04-29T11:20:32Z)
  - `faa7e80` test(recipes): add widget and integration tests for recipe flow — Dalton Djoesman (2026-05-10T14:54:26Z)
  - `b0fe2c9` Merge main into feat/recipesPage — Dalton Djoesman (2026-05-10T14:57:54Z)
  - `4667366` feat(catalog-ui): improvement — Dalton Djoesman (2026-05-10T15:28:25Z)
  - `90f359c` feat(recipes): support custom recipe metadata and rules — Dalton Djoesman (2026-05-10T16:23:12Z)
  - `bc0278e` feat(recipes): merge global and user custom recipe streams — Dalton Djoesman (2026-05-10T16:23:33Z)
  - `146bdd3` feat(catalog-ui): show custom recipes and badge in cards — Dalton Djoesman (2026-05-10T16:24:39Z)
  - `a2926cf` feat(recipes): add create/edit flow for user custom recipes — Dalton Djoesman (2026-05-10T16:25:31Z)
  - `51864c5` test(recipes): cover custom recipe merge and create/edit — Dalton Djoesman (2026-05-10T16:26:08Z)

> Closes: #110 
> Customized recipes implementation

---

### PR #124 — fixed camera layout and improved ui

- **Author:** Isaac Santos
- **Created:** 2026-05-11T09:37:43Z
- **Closed:** 2026-05-12T23:32:22Z
- **Merged:** 2026-05-12T23:32:22Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/barcodeAPI` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Miguel Rocha
- **Reviews:** —
- **Commits (2):**
  - `d602a1b` added an integration test — Isaac Santos (2026-05-11T10:18:07Z)
  - `00bbd69` Fix failing test — Miguel Rocha (2026-05-12T23:30:08Z)

> Closes #99 
> Because of the work already done on sprint 0 prototype, only a few changes for the camera layout and ui were needed.

---

### PR #125 — Feat/fuzzy ingredient matching

- **Author:** Isaac Santos
- **Created:** 2026-05-11T10:29:15Z
- **Closed:** 2026-05-12T23:46:06Z
- **Merged:** 2026-05-12T23:46:06Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/fuzzyIngredientMatching` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Miguel Rocha
- **Reviews:** —
- **Commits (5):**
  - `00f1ade` fixed camera layout and improved ui — Isaac Santos (2026-05-11T09:08:09Z)
  - `cfd3a67` feat: implement fuzzy ingredient matching algorithm using levenshtein… — Isaac Santos (2026-05-11T09:33:02Z)
  - `50c19f2` cahnged the api expiry date for a suggeetion — Isaac Santos (2026-05-11T09:53:31Z)
  - `52750db` added some tests — Isaac Santos (2026-05-11T10:26:37Z)
  - `fce3b19` fix merge conflicts, restore branch UI, fix flaky daysLeft test — Miguel Rocha (2026-05-12T23:43:26Z)

> Closes #100 
> Because of the work done on sprint 0 prototype, I've only improved the logic to a more robust implementation and added tests.

---

### PR #126 — Feat/72hours expiring food notification with pantry redirection

- **Author:** Gustavo Bastos
- **Created:** 2026-05-12T09:02:49Z
- **Closed:** 2026-05-12T23:59:40Z
- **Merged:** 2026-05-12T23:59:40Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/72hoursExpiringFoodNotification` → `main`
- **Labels:** —
- **Assignees:** —
- **Milestone:** —
- **Reviewers requested:** Miguel Rocha
- **Reviews:** —
- **Commits (3):**
  - `c5c2e09` 72 hours filter added and now the notification also filters by 72 hou… — Gustavo Bastos (2026-05-12T04:44:06Z)
  - `a1c1adc` notification redirection done and all tests are passing( unit and int… — Gustavo Bastos (2026-05-12T08:41:20Z)
  - `458eedf` Merge of main. Fixed tests not working — Miguel Rocha (2026-05-12T23:57:12Z)

> closes #94 #96
> Expiring food notification with food items that will expire in the next 72 hours.
> When the user taps the notification, those items are shown in a pre-filtered pantry view.

---

### PR #127 — Feat/scanner adding expired warning

- **Author:** Miguel Lopes
- **Created:** 2026-05-12T19:07:31Z
- **Closed:** 2026-05-12T20:17:10Z
- **Merged:** 2026-05-12T20:17:10Z
- **Merged by:** Miguel Lopes
- **State:** MERGED
- **Branch:** `feat/scannerAddingExpiredWarning` → `main`
- **Labels:** —
- **Assignees:** Miguel Lopes
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (3):**
  - `01ff5b5` warning when adding expired items and adding logic altered to also be… — Miguel Lopes (2026-05-12T16:37:26Z)
  - `c51485d` quick buttons fixed — Miguel Lopes (2026-05-12T16:45:39Z)
  - `f6425ee` added tests — Miguel Lopes (2026-05-12T18:52:50Z)

> *(no description)*

---

### PR #128 — Feat/confirmation card

- **Author:** Isaac Santos
- **Created:** 2026-05-12T21:55:30Z
- **Closed:** 2026-05-13T00:11:13Z
- **Merged:** 2026-05-13T00:11:13Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `feat/confirmationCard` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Miguel Rocha, Dalton Djoesman
- **Reviews:** —
- **Commits (4):**
  - `a438259` improved the card layout and style — Isaac Santos (2026-05-11T10:47:14Z)
  - `e6867a6` merge conflict — Isaac Santos (2026-05-12T21:53:13Z)
  - `adc5d6d` fixed widget tests — Isaac Santos (2026-05-12T22:10:43Z)
  - `a8751e7` Merge main. Fix tests — Miguel Rocha (2026-05-13T00:10:55Z)

> Closes #103 
> Improved the layout and flow of the confirmation card from the sprint 0 prototype.

---

### PR #129 — AI Tool Documentation

- **Author:** Miguel Rocha
- **Created:** 2026-05-12T22:38:31Z
- **Closed:** 2026-05-12T22:54:42Z
- **Merged:** 2026-05-12T22:54:42Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `docs/AI-Tool` → `main`
- **Labels:** Sprint 2
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (1):**
  - `f0fb608` AI Tool Documentation — Miguel Rocha (2026-05-12T22:37:36Z)

> AI Tool Use File

---

### PR #130 — Chore/code improvement sprint2

- **Author:** Miguel Rocha
- **Created:** 2026-05-13T01:12:49Z
- **Closed:** 2026-05-13T09:06:34Z
- **Merged:** 2026-05-13T09:06:34Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `chore/code_improvement_sprint2` → `main`
- **Labels:** MisterAI
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (3):**
  - `e4834d4` Mutilple small code improvements — Miguel Rocha (2026-05-13T00:22:57Z)
  - `316aeea` Improved testing functionalities — Miguel Rocha (2026-05-13T00:38:18Z)
  - `97f70a8` New macos files — Miguel Rocha (2026-05-13T01:11:56Z)

> PR with the small code improvements and a lot of testing

---

### PR #131 — Docs/sprint2

- **Author:** Miguel Rocha
- **Created:** 2026-05-13T14:07:00Z
- **Closed:** 2026-05-13T14:07:16Z
- **Merged:** 2026-05-13T14:07:16Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `docs/Sprint2` → `main`
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (2):**
  - `d13bf73` Sprint 2 documentation — Miguel Rocha (2026-05-13T10:58:18Z)
  - `c8ac528` Finishing sprint 2 documentation — Miguel Rocha (2026-05-13T14:05:58Z)

> Documentation

---

### PR #148 — (feat) pantry item removal

- **Author:** Miguel Rocha
- **Created:** 2026-05-14T12:19:29Z
- **Closed:** 2026-05-20T16:20:36Z
- **Merged:** 2026-05-20T16:20:36Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/pantryItemRemoval` → `main`
- **Labels:** MisterAI
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (4):**
  - `ea46321` Item deletion logic + UI button for single — Miguel Rocha (2026-05-14T11:35:28Z)
  - `699d04b` Bulk item removal logic + UI — Miguel Rocha (2026-05-14T11:54:22Z)
  - `cbef218` Improved filters on pantry to be removable on re-click and auto-sorted — Miguel Rocha (2026-05-14T12:02:05Z)
  - `fac162e` Extensive testing implemented. Mister AI — Miguel Rocha (2026-05-14T12:17:38Z)

> Includes logic and UI for pantry item removal. Includes required testing, as well as some small changes to the way pantry filters work. 
> Closes #134 
> Closes #132 
> Closes #133

---

### PR #149 — Feat/smart recommendation

- **Author:** Dalton Djoesman
- **Created:** 2026-05-18T14:53:28Z
- **Closed:** 2026-05-20T16:19:15Z
- **Merged:** 2026-05-20T16:19:15Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/smartRecommendation` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (8):**
  - `b676fc6` feat(recipes): add pantry index for ingredient-type matching — Dalton Djoesman (2026-05-18T13:49:16Z)
  - `719845d` feat(recipes): add recipe scoring and ranking by pantry overlap — Dalton Djoesman (2026-05-18T13:49:40Z)
  - `daa8b0a` feat(recipes): rank recipe suggestions using pantry data — Dalton Djoesman (2026-05-18T13:49:57Z)
  - `57dbd21` feat(recipes): show pantry match badges on recipe cards — Dalton Djoesman (2026-05-18T13:50:12Z)
  - `a537f4f` fix(recipes): prevent recipe card overflow when expiring badges show — Dalton Djoesman (2026-05-18T14:50:01Z)
  - `73ec5fa` feat(recipes): add pantry status labels for ingredient rows — Dalton Djoesman (2026-05-18T14:50:17Z)
  - `9c5415a` feat(recipes): add ingredient row widget with pantry availability UI — Dalton Djoesman (2026-05-18T14:50:35Z)
  - `54c71fb` feat(recipes): show pantry status on recipe detail ingredients — Dalton Djoesman (2026-05-18T14:51:31Z)

> Closes: #146

---

### PR #150 — Feat/sort recipes page

- **Author:** Dalton Djoesman
- **Created:** 2026-05-19T10:04:15Z
- **Closed:** 2026-05-20T16:20:12Z
- **Merged:** 2026-05-20T16:20:12Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/sort-recipesPage` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (12):**
  - `b676fc6` feat(recipes): add pantry index for ingredient-type matching — Dalton Djoesman (2026-05-18T13:49:16Z)
  - `719845d` feat(recipes): add recipe scoring and ranking by pantry overlap — Dalton Djoesman (2026-05-18T13:49:40Z)
  - `daa8b0a` feat(recipes): rank recipe suggestions using pantry data — Dalton Djoesman (2026-05-18T13:49:57Z)
  - `57dbd21` feat(recipes): show pantry match badges on recipe cards — Dalton Djoesman (2026-05-18T13:50:12Z)
  - `a537f4f` fix(recipes): prevent recipe card overflow when expiring badges show — Dalton Djoesman (2026-05-18T14:50:01Z)
  - `73ec5fa` feat(recipes): add pantry status labels for ingredient rows — Dalton Djoesman (2026-05-18T14:50:17Z)
  - `9c5415a` feat(recipes): add ingredient row widget with pantry availability UI — Dalton Djoesman (2026-05-18T14:50:35Z)
  - `54c71fb` feat(recipes): show pantry status on recipe detail ingredients — Dalton Djoesman (2026-05-18T14:51:31Z)
  - `3d1250e` feat(recipes): add catalog sort, group, and selection utilities — Dalton Djoesman (2026-05-19T10:00:44Z)
  - `77df0b4` feat(recipes): add sort/group controls and group drill-down on catalog — Dalton Djoesman (2026-05-19T10:00:58Z)
  - `b0b4023` test(recipes): add widget tests for catalog sort and group navigation — Dalton Djoesman (2026-05-19T10:02:35Z)
  - `b5558d9` test(recipes): add widget tests for catalog sort and group navigation — Dalton Djoesman (2026-05-19T10:02:46Z)

> Closes: #145 , #147 
> recipes page sort and group by infrastructure done.

---

### PR #152 — Feat/calendar improvement

- **Author:** Isaac Santos
- **Created:** 2026-05-20T16:40:58Z
- **Closed:** 2026-05-21T14:30:51Z
- **Merged:** 2026-05-21T14:30:51Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/calendarImprovement` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman
- **Reviews:** —
- **Commits (4):**
  - `e0b8060` modified the firebase rules — Isaac Santos (2026-05-20T16:36:18Z)
  - `ca8e456` shceduled meals service — Isaac Santos (2026-05-20T16:37:38Z)
  - `b52e454` shceduled meals — Isaac Santos (2026-05-20T16:38:05Z)
  - `6b32409` calendar — Isaac Santos (2026-05-20T16:38:30Z)

> Closes #135 and #136 and #137
> Added the planned meals and calendar page with the subtract ingredients logic.

---

### PR #153 — Feat/image data base

- **Author:** Dalton Djoesman
- **Created:** 2026-05-21T14:32:38Z
- **Closed:** 2026-05-21T14:36:15Z
- **Merged:** 2026-05-21T14:36:15Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/image-dataBase` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (7):**
  - `58e95d3` feat(catalog): placeholder de imagem e displayImage nos tipos de ingr… — Dalton Djoesman (2026-05-20T16:13:05Z)
  - `06691eb` fix(pantry): não persistir fotos da API no despensa por tipo — Dalton Djoesman (2026-05-20T16:13:57Z)
  - `54302b4` feat(pantry): imagem a partir do catálogo e suporte a assets nas cartas — Dalton Djoesman (2026-05-20T16:14:28Z)
  - `75422c4` feat(ui): campos de imagem por URL ou asset (receita e ingrediente) — Dalton Djoesman (2026-05-20T16:15:10Z)
  - `ed0534e` chore(ios): NSCameraUsageDescription para o leitor de código de barras — Dalton Djoesman (2026-05-20T16:15:28Z)
  - `139353d` Merge remote-tracking branch 'origin/main' into feat/image-dataBase — Dalton Djoesman (2026-05-21T12:39:43Z)
  - `6fb00fe` images association update — Dalton Djoesman (2026-05-21T13:23:46Z)

> Link images: recipes and ingredients

---

### PR #154 — Feat/confirmation card prettier

- **Author:** Isaac Santos
- **Created:** 2026-05-24T11:54:49Z
- **Closed:** 2026-05-26T10:44:51Z
- **Merged:** 2026-05-26T10:44:51Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/confirmationCard` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Gustavo Bastos
- **Reviews:** —
- **Commits (3):**
  - `68e6785` merged the search tab and the barcode tab — Isaac Santos (2026-05-20T14:11:59Z)
  - `1e9a5d4` Resolve merge conflict in scanner and improve layout — Isaac Santos (2026-05-24T11:34:37Z)
  - `4980429` amde the ocnfirmation card prettier — Isaac Santos (2026-05-24T11:53:17Z)

> Closes #151 
> Closes #103

---

### PR #156 — Feat/nutritional info

- **Author:** Isaac Santos
- **Created:** 2026-05-26T11:39:23Z
- **Closed:** 2026-05-26T11:50:36Z
- **Merged:** 2026-05-26T11:50:36Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/nutritionalInfo` → `main`
- **Labels:** —
- **Assignees:** Isaac Santos, Miguel Lopes
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Gustavo Bastos
- **Reviews:** —
- **Commits (7):**
  - `7f2c981` nutritional info — Miguel Lopes (2026-05-24T15:56:24Z)
  - `7456228` added unavailable nutritional info message — Miguel Lopes (2026-05-24T16:25:02Z)
  - `fde54a0` update app icons — Miguel Lopes (2026-05-26T11:15:32Z)
  - `0f591fe` splash screen — Miguel Lopes (2026-05-26T11:28:14Z)
  - `a47ca85` missing files — Miguel Lopes (2026-05-26T11:32:00Z)
  - `5890daf` splash not fullscreen — Miguel Lopes (2026-05-26T11:36:43Z)
  - `2481559` Merge branch 'main' into feat/nutritionalInfo — Isaac Santos (2026-05-26T11:50:16Z)

> Closes #112 #114 #115

---

### PR #157 — UI

- **Author:** Dalton Djoesman
- **Created:** 2026-05-26T11:46:01Z
- **Closed:** 2026-05-26T11:46:43Z
- **Merged:** 2026-05-26T11:46:43Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `ui` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (17):**
  - `0ebec3c` nav bar refinement — Dalton Djoesman (2026-05-26T08:56:48Z)
  - `87329f9` nav bar refinement — Dalton Djoesman (2026-05-26T08:56:58Z)
  - `ffd4f7b` feat(theme): add shared light theme module — Dalton Djoesman (2026-05-26T10:35:00Z)
  - `823bb4c` feat(home): use shared theme and floating tab bar — Dalton Djoesman (2026-05-26T10:35:11Z)
  - `328b965` feat(auth): align feedback with theme semantics — Dalton Djoesman (2026-05-26T10:35:22Z)
  - `cb588b8` feat(scanner): streamline add-to-pantry flow — Dalton Djoesman (2026-05-26T10:35:36Z)
  - `80ecaff` feat(ui): polish pantry tab and recipe search chrome — Dalton Djoesman (2026-05-26T10:35:49Z)
  - `f979638` test(widget): update scanner and pantry tests — Dalton Djoesman (2026-05-26T10:35:59Z)
  - `63b1962` test(integration): align finders with Portuguese UI — Dalton Djoesman (2026-05-26T10:36:09Z)
  - `17b39ee` feat(ui): add CatalogCenterDialog for recipe catalog pickers — Dalton Djoesman (2026-05-26T11:31:40Z)
  - `9c07009` refactor(models): centralize food expiry parsing and PT day labels — Dalton Djoesman (2026-05-26T11:31:50Z)
  - `6e43bea` feat(pantry): replace filters with category/validity grouping — Dalton Djoesman (2026-05-26T11:31:59Z)
  - `5f2ee96` feat(calendar): stream upcoming meals and pick next scheduled slot — Dalton Djoesman (2026-05-26T11:32:08Z)
  - `7fe58a4` feat(home): add card listing the three soonest expiring pantry items — Dalton Djoesman (2026-05-26T11:32:17Z)
  - `6c04cce` feat(scanner): show next meal and expiring foods on the home tab — Dalton Djoesman (2026-05-26T11:32:27Z)
  - `bf6c107` Merge remote-tracking branch 'origin/main' into feat/confirmationCard — Dalton Djoesman (2026-05-26T11:39:44Z)
  - `0b27825` refactor test — Dalton Djoesman (2026-05-26T11:44:22Z)

> Closes: #155

---

### PR #158 — Safe area missing in some pages

- **Author:** Dalton Djoesman
- **Created:** 2026-05-27T14:03:52Z
- **Closed:** 2026-05-27T14:20:27Z
- **Merged:** 2026-05-27T14:20:27Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `fix/recipePage` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman, Isaac Santos
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (2):**
  - `93affd8` paddin fix — Dalton Djoesman (2026-05-27T14:02:33Z)
  - `f5cda9d` fixed the bar error — Isaac Santos (2026-05-27T14:14:52Z)

> Added safe area to some pages, to fix the nav bar of the phone interfering with the app.

---

### PR #159 — Feat/user rating

- **Author:** Dalton Djoesman
- **Created:** 2026-05-27T14:04:12Z
- **Closed:** 2026-05-27T14:04:31Z
- **Merged:** 2026-05-27T14:04:31Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/user-rating` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (2):**
  - `67d1c85`  user_rating done but integration tests failing. run this in smart_by… — Gustavo Bastos (2026-05-27T04:24:33Z)
  - `9247ff1` testes fix' — Dalton Djoesman (2026-05-27T13:29:30Z)

> Closes: #144  #141  #142 #116

---

### PR #160 — Feat/rating group

- **Author:** Dalton Djoesman
- **Created:** 2026-05-27T14:34:23Z
- **Closed:** 2026-05-27T14:34:34Z
- **Merged:** 2026-05-27T14:34:34Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/ratingGroup` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (4):**
  - `77335f5` feat(ratings): add watchAllRatings stream for catalog grouping — Dalton Djoesman (2026-05-27T14:31:35Z)
  - `46ab091` feat(recipes): add ratings grouping to recipe catalog utils — Dalton Djoesman (2026-05-27T14:31:40Z)
  - `0ff7c11` feat(recipes): wire ratings stream into recipe suggestions screen — Dalton Djoesman (2026-05-27T14:31:56Z)
  - `ee2bcd1` test(recipes): cover ratings grouping in utils and suggestions screen — Dalton Djoesman (2026-05-27T14:32:12Z)

> Closes: #143 
> rating group

---

### PR #161 — changelog + sprintRetrospective

- **Author:** Gustavo Bastos
- **Created:** 2026-05-27T14:40:30Z
- **Closed:** 2026-05-27T14:41:02Z
- **Merged:** 2026-05-27T14:41:02Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `feat/sprint3/changelog_sprintReview` → `main`
- **Labels:** —
- **Assignees:** Gustavo Bastos
- **Milestone:** —
- **Reviewers requested:** Isaac Santos
- **Reviews:** —
- **Commits (1):**
  - `43456f7` done — Gustavo Bastos (2026-05-27T14:38:38Z)

> *(no description)*

---

### PR #162 — Feat/delete custom recipe

- **Author:** Dalton Djoesman
- **Created:** 2026-05-27T16:20:07Z
- **Closed:** 2026-05-27T16:20:19Z
- **Merged:** 2026-05-27T16:20:19Z
- **Merged by:** Dalton Djoesman
- **State:** MERGED
- **Branch:** `feat/deleteCustomRecipe` → `main`
- **Labels:** —
- **Assignees:** Dalton Djoesman
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** —
- **Commits (4):**
  - `7acb552` chore(catalog): point Carrot ingredient image to direct CDN URL — Dalton Djoesman (2026-05-27T16:17:46Z)
  - `475e508` chore(db): allow ingredient-only Firestore upload from CSV — Dalton Djoesman (2026-05-27T16:18:04Z)
  - `daac059` feat(recipes): delete custom recipes from details with confirmation — Dalton Djoesman (2026-05-27T16:18:26Z)
  - `3ccaf9a` feat(scanner): show add-to-pantry form in a dialog after match — Dalton Djoesman (2026-05-27T16:18:39Z)

> Closes: #108

---

### PR #163 — Pitch added to README.md

- **Author:** Miguel Rocha
- **Created:** 2026-06-12T19:28:37Z
- **Closed:** 2026-06-12T19:29:31Z
- **Merged:** 2026-06-12T19:29:31Z
- **Merged by:** Isaac Santos
- **State:** MERGED
- **Branch:** `docs/pitch` → `main`
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** —
- **Reviews:** Isaac Santos (APPROVED, 2026-06-12T19:29:22Z)
- **Commits (1):**
  - `a488bc5` Pitch added to README.md — Miguel Rocha (2026-06-12T19:24:08Z)

> *(no description)*

---

### PR #164 — Added link in README to AI Tool Documentation

- **Author:** Miguel Rocha
- **Created:** 2026-06-25T11:34:09Z
- **Closed:** 2026-06-25T11:35:26Z
- **Merged:** 2026-06-25T11:35:26Z
- **Merged by:** Miguel Rocha
- **State:** MERGED
- **Branch:** `docs/AI-Tool-link` → `main`
- **Labels:** —
- **Assignees:** Miguel Rocha
- **Milestone:** —
- **Reviewers requested:** Dalton Djoesman, Isaac Santos
- **Reviews:** —
- **Commits (1):**
  - `850a1fb` Added link in README to AI Tool Documentation — Miguel Rocha (2026-06-25T11:31:29Z)

> Added AI Tool use link to README as requested by teacher

---
