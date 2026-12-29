# Bukora · product specification

Independent, offline iPhone workshop for planning pantry quantities and minimizing food waste. A user creates, names, edits and removes their own domain records. Detail routes: UseFirst, Portions, MealPlan. Settings includes the published HTTPS privacy policy with a bundled offline copy and persistent action milestones. No login, third-party SDK, remote routing or shipped sample data.

English. SwiftUI + MVVM. iOS 18 minimum with iPhone as target family. Data is encoded to an atomic JSON file in Application Support.

## Domain rules

**Use-first lane:** all ingredients are ordered by the user's planned use date, calculated from the original entry date. It is not a food safety estimate.

**Portion bench:** divide available grams by grams per portion; only complete portions count. Plan one or more servings, then show grams needed, leftovers or a specific shortfall.

**Meal board:** reservations consume no inventory. Recording a cooked meal decrements the actual stock and removes its reservation. An overbooked batch after editing stock is flagged; reservations can be cancelled.
