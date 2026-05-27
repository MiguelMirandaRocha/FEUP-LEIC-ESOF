# Sprint 3 Retrospective — SmartByte

**Start Date:**  2026-05-13

**End Date:** 2026-05-27

**Sprint Total Duration:** 2 weeks

**Class:** 2LEIC13

**Group:** 3


---

## Overview

Sprint 3 successfully maintained the strong momentum and steady pace established in Sprint 2. We delivered nearly all the remaining features planned for the project, including unified ingredient input, responsive error handling for the barcode scanner, user ratings, recipe nutritional information, calendar scheduling, and pantry item removal. While we did not manage to complete the Grocery List feature, we are highly satisfied with the app's overall maturity and functionality.

---

## What Went Well

### 1. Consistent Testing Discipline

We successfully implemented and maintained a rigorous testing approach throughout the sprint. By defining and following clear testing standards from the beginning, we were able to validate our work continuously rather than leaving it to the end.
**Impact**: Higher confidence in the codebase, fewer bugs during integration, and a direct fix to the testing issues we faced in Sprint 2.

### 2. Effective Task Delegation

We distributed tasks efficiently and fairly right at the sprint planning phase. Everyone knew exactly what they were responsible for from day one, which allowed the team to hit the ground running without hesitation or confusion.
**Impact**: A balanced workload and high team velocity right from the start of the sprint.
---

### 3. Feature Delivery

All five user story / features planned for the sprint were delivered:

- Add Ingredient via Barcode - (#62)
- Recipe's Nutritional Rating - (#59)
- Recipe's User Rating - (#58)
- Recipe Recommendation based on Ingredients - (#63)
- Digital Pantry Inventory - (#57)


We are incredibly proud of the current state of the app. With the successful delivery of these complex features, we have achieved near-total feature completeness for the project.


### 4. Smart Recipe Recommendation Algorithm

We successfully designed and implemented the algorithm used to score and suggest recipes based on the user's pantry inventory. The team managed to crack the core technical challenge: finding the precise mathematical balance between two competing priorities. The algorithm now elegantly maximizes the quantity of expiring ingredients used in a single recipe, while also heavily weighting individual items that are the closest to their expiration date.
**Impact**: The app now provides intelligent, highly relevant recipe suggestions that actively help users reduce food waste, fulfilling one of the core value propositions of SmartByte.

---

## What Went Wrong

### 1. Underestimating UI Polish and Stabilization

We underestimated the amount of time and effort required to refine the user interface and stabilize our new functionalities. Ensuring the app looked polished and functioned smoothly took priority, but it consumed much more of our sprint capacity than anticipated.
**Impact**: We ran out of time and had to drop the Grocery List feature from the sprint scope entirely.
**Root cause**: UI refinement and bug fixing were not accurately estimated during sprint planning, failing to account for how time-consuming design tweaks can be.

---

## Puzzles


### Grocery List Implementation
 Because the Grocery List feature was left out of this sprint, it remains an open item. We need to decide if this feature is strictly necessary for our final project delivery or if we should officially cut it from the scope to focus entirely on polishing the existing core features.
What We Learned

---

## What We Learned


- UI takes time: Making an application look beautiful and function without visual bugs requires a significant time investment that must be explicitly accounted for during sprint planning.

- Upfront planning pays off: The contrast between our earlier sprints and this one proves that assigning tasks clearly from day one and communicating proactively eliminates merge conflicts and blockers.
    
---

## Summary

Sprint 3 was highly successful, bringing the app to a near-finished state. Despite underestimating the time needed for UI stabilization and leaving the Grocery List incomplete, our improved testing, communication, and task delegation allowed us to deliver a robust, cohesive application. We are in an excellent position heading into the final stages of the project.
