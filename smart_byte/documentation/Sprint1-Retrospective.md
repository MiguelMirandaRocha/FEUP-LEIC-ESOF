# Sprint 1 Retrospective — SmartByte

**Start Date:** 2026-04-08

**End Date:** 2026-04-22

**Sprint Total Duration:** 2 weeks

**Class:** 2LEIC13

**Group:** 3


---

## Overview

Sprint 1 was a difficult for the team. While we delivered some working features, the sprint was significantly impacted by poor backlog organization and a costly investigation (on how MCP works and how it could be implemented) that yielded no implementation. This retrospective documents those failures, reflects on what we learned, and plans concrete changes to be applied to Sprint 2.

---

## What Went Well

- The ingredient core features were implemented and properly tested: Base Ingredient List, Adding ingredient based of list, adding custom user ingredients. 
- The iOS crash bug was identified and patched despite being a third-party library issue.
- The team reached a unanimous, informed decision on the Edamam MCP — even if the process took too long, we avoided introducing a dependency that would not have served us.

---

## What Went Wrong

### 1. Edamam MCP Research — High Cost, No Output

A significant portion of the sprint was spent investigating whether to integrate Edamam's MCP.

Ultimately, we decided against it. The integration of this technlogy would not allow us to implement some of the desired features. 

**Impact:** This represented a meaningful chunk of sprint capacity that produced zero "usable" features. This should have been done in Sprint 0, however, due to only finding out about the possibility of this implementation late in Sprint 0, we were unable to do it then.

---

### 2. Disorganized Product Backlog (PBL)

Our PBL entered the sprint in poor shape. Issues were vaguely scoped, and the main problem was that dependencies between them weren't stated properly. Some time was spent developing recipes when we didn't even make sure how ingredients would be implemented. This made some of the work completely useless. 

**Impact:** Reduced focus, useless development. 
**Root cause:** We treated the PBL as a living notes document. Backlog refinement was never properly scheduled. 

---

## What We Learned

- **A messy backlog directly destroys sprint velocity.** A properly structured backlog helps the team actually make quick progress.

---

## Plan for Sprint 2

To directly address what failed, we are committing to the following:

### Process Changes

- **Backlog refinement session before sprint planning** — all PBIs entering the sprint must be clearly structured and tied to user story.

---

## Summary

Sprint 1 delivered less than it should have. Too much research time and a disorganized backlog were both failures in our part. Sprint 2 will focus on actually developping the missing core features our app still lacks. 
