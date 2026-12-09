# Core
## Requirements
1. Accept tasks
2. Display tasks
3. Optimize task scheduling based on:
* Length (Ranked)
* Complexity
4. Users provide feedback about their performance of each task for continued schedule optimization.

## Architecture
1. Hexagonal
2. Layers
* Domain
* Infrastructure
* Presentation
3. Features
* Tasks
* Optimizer
* Stats

## Initial scheduler behavior
* Add a task with a title, estimated minutes, and complexity from 1 (simplest) to 5 (most complex).
* Schedule pending tasks by shortest estimated duration, then lowest complexity; preserve creation order for exact ties.
* Record actual minutes as task feedback. Future estimates are calibrated using the running average of actual-to-estimated duration ratios for tasks with the same complexity.
* The public API is accessed using the command iex -S mix.
* Functions in the API include `ScheduleSpace.new/0`, `add_task/2`, `list_tasks/1`, `schedule/1`, `record_feedback/3`, and `stats/1`.

# Calender
## Requirements
1. Accepts previously created tasks and new tasks.
2. When inserting a previously created task, it sets the duration to be the average time of the task.
3. When inserting a new task it sets the time of the task based on its complexity. Once the actual time is reported, this new task is added to the set of previously created tasks.
4. At a set point in time that the user choses, they should report the actual time it took to do the task/tasks. These points in time can either include right at the end of the task time window for each task, or at a specific time of the day that they choose.

## Step-by-step Plan
1. **Settle the calendar rules.** Decide how users identify a previously created task (prefer a stable task or template ID over title alone), what to do when no history exists for a complexity level, which feedback checkpoint modes to support (task-window end, a user-selected daily time, or both), and how dates and time zones are handled.
2. **Model task history and calendar entries.** Distinguish reusable task history from scheduled task instances. Store actual-duration samples for matching tasks so a reused task can use its own historical average; retain complexity-based history or configurable defaults for new tasks.
3. **Implement estimate selection.** Estimate reused tasks from their historical average and new tasks from their complexity. Define and test the fallback when there is not enough history. Keep estimation logic separate from persistence and presentation.
4. **Add calendar scheduling.** Create a calendar feature module that accepts existing and new tasks, assigns estimates, and creates dated or time-windowed entries. Reuse the current optimizer where its ordering rules fit, and define how to handle tasks that do not fit, schedule conflicts, or unavailable time.
5. **Support feedback checkpoints.** Add a configurable feedback policy for task-window-end and/or user-selected daily reporting times. Track entries that need feedback, accept actual minutes, and update the appropriate task history so future estimates improve.
6. **Expose the feature through the public API.** Add calendar operations for scheduling and listing entries, setting feedback times, and recording actual durations. Follow the existing immutable-store pattern and return explicit errors for invalid input or missing entries.
7. **Add focused tests.** Cover historical-average estimates, complexity-based estimates and their fallback, feedback timing modes, feedback updating future estimates, and calendar scheduling edge cases. Keep existing task scheduling and feedback behavior covered.
8. **Document usage and decisions.** Update the README with calendar examples and the new API. The project is currently API-only, so treat UI or notification delivery as a later integration unless it is explicitly in scope.

**Recommended first milestone:** agree on task identity, the no-history estimate fallback, and feedback checkpoint behavior, since these choices determine the data model and scheduling API.
