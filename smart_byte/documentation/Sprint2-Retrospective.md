# Sprint 2 Retrospective — SmartByte

**Start Date:** 2026-04-22

**End Date:** 2026-05-13

**Sprint Total Duration:** 3 weeks

**Class:** 2LEIC13

**Group:** 3


---

## Overview

Sprint 2 was a significant improvement over Sprint 1. The team entered with a good backlog, clear dependencies between issues, and a good understanding of what needed to be built. As a result, we delivered all planned core features — ingredients page, recipe catalog, barcode flow, and the notification system — and are satisfied with the current state of the app. This retrospective documents what improved, what still needs attention, and what we carry into Sprint 3.

---

## What Went Well

### 1. Organization and Backlog Structure

Directly addressing the main failure of Sprint 1, we ran a backlog refinement session before sprint planning. Every issue entering the sprint had a clear scope, acceptance criteria, and stated dependencies. This meant no work was done on top of unstable foundations, and parallel development rarely blocked on another team member's output. This was clearly seen on verifying pull requests. 

**Impact:** Higher velocity, less rework, and a much calmer sprint overall.

---

### 2. Feature Delivery

All four user story / features planned for the sprint were delivered:

- Ingredients;
- Recipes catalog; 
- Barcode implementation; 
- Notification system;

We are happy with the current state of the app. Only one or two core features remain, and having this foundation in place makes those significantly easier to implement.

---

## What Went Wrong

### 1. Testing

Our testing approach was flagged as insufficient approximately one week into Sprint 2 — too late to fully course-correct within the same sprint. While we made improvements, some weaknesses carried over from Sprint 1 are still visible in the test suite.

**Impact:** Reduced confidence in some features and potential gaps in coverage that could surface later.
**Root cause:** The feedback came late and was not part of our definition of done from the start. We did not have a clear testing standard agreed upon as a team before the sprint began.

---

## Puzzles

### Recipe Images

We have not yet found a satisfactory way to provide images for all recipes in the app. Custom recipes added by users have no image source, and the current approach leaves many recipe cards without visuals, which degrades the experience.

This is an open problem going into Sprint 3.

---

## What We Learned

- A well-structured backlog is the single biggest lever on sprint velocity. The contrast with Sprint 1 was immediately noticeable.
- Testing standards need to be defined before the sprint starts, not corrected mid-sprint. Late feedback on process issues is expensive.

---

## Plan for Sprint 3

### Keep wdoing 
- Keep working on maintaining an organized PBL. 

### Process Changes

- Define a concrete testing checklist as part of the definition of done before Sprint 3 planning — unit tests, acceptance tests, and manual verification steps agreed upfront.

---

## Summary

Sprint 2 delivered on its goals. Better organization translated directly into better output, and the app is now in a good state.
