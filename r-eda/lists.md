# Lists (Heterogeneous Collections) and Sequences

## Why Learn Lists and Sequences in Data Analytics?

Imagine you are saving metadata about a machine learning model run to track its performance. You need to store:
* The algorithm name: `"Random Forest"`
* The final test accuracy: `0.945` (a decimal)
* The epoch counts: `1 to 5` (a sequence of integers)
* The loss values at each epoch: `0.55`, `0.32`, `0.21`, `0.15`, `0.10` (a numeric vector)

A vector cannot hold this information because it requires all elements to be of the exact same type and dimension. 

In R, the structure we use to pack different types of data together is a **List**. A list can store variables, vectors, functions, and even other lists inside it. Additionally, we need R's **sequence** tools to easily generate ranges of numbers like epoch counts.

---

## 1. Creating Lists: Unnamed vs. Named Lists
In R, we create lists using the `list()` function. Unlike vectors, lists can store **heterogeneous** values (strings, numbers, logicals, vectors, and even nested lists). Giving each slot a **name** makes your code much easier to read:

```r
# Creating a named list representing a student profile
student_profile <- list(
  name        = "Alice",
  age         = 21,
  is_enrolled = TRUE,
  quiz_scores = c(95, 88, 92)
)

print(student_profile)

# Accessing named elements with '$' or double brackets '[[]]'
print(student_profile$name)             # "Alice"
print(student_profile[["quiz_scores"]]) # 95 88 92

# Adding a new named slot to an existing list
student_profile$major <- "Data Science"
print(student_profile$major)            # "Data Science"

# Lists can also contain other lists (nested lists)
course_runs <- list(
  fall   = list(students = 45, avg_grade = 88.5),
  spring = list(students = 52, avg_grade = 91.0)
)
print(course_runs$spring$avg_grade)     # 91
```

---

## 2. List Indexing: `[ ]` vs. `[[ ]]` vs. `$`
>[!IMPORTANT] THE GOLDEN RULE OF R LIST INDEXING
> When retrieving items from a list, R differentiates between single brackets `[ ]` and double brackets `[[ ]]`:
> * **Single brackets `[ ]`** return a **sub-list** (a smaller cargo box still wrapped as a list).
> * **Double brackets `[[ ]]`** (or **`$name`** for named lists) return the **actual element** inside that slot.

Think of `model_run <- list(algo = "Random Forest", acc = 0.945, loss = c(0.55, 0.32))` as a train made of cargo boxes:

| Syntax | Analogy | Returned Value | Returned Class | Math / Vector Ops Work Directly? |
| :--- | :--- | :--- | :--- | :--- |
| `model_run[2]` | The 2nd cargo box itself | A 1-item sub-list (`list(acc = 0.945)`) | `"list"` | No (still wrapped as a list) |
| `model_run[[2]]` | The contents inside box 2 | `0.945` | `"numeric"` | Yes (`model_run[[2]] * 100` works) |
| `model_run[["acc"]]` | Contents of box `"acc"` (quotes required) | `0.945` | `"numeric"` | Yes |
| `model_run$acc` | Contents of box `"acc"` (shortcut) | `0.945` | `"numeric"` | Yes |

* When using double brackets `[[ ]]` with a name, always put the name in quotes (`model_run[["acc"]]`), or pass a numeric index (`model_run[[2]]`).
* With `$`, you do not need quotes (`model_run$acc`).

```r
model_run <- list(
  algo = "Random Forest",
  acc  = 0.945,
  loss = c(0.55, 0.32, 0.21, 0.15, 0.10)
)

# Get the second item as a sub-list
sub_list <- model_run[2]
print(class(sub_list))     # "list"

# Get the actual numeric value of accuracy
accuracy <- model_run[[2]] # Same as model_run$acc
print(class(accuracy))     # "numeric"
print(paste("Accuracy %:", accuracy * 100)) # "Accuracy %: 94.5"
```

---

## 3. Sequences in R
In R, generating a sequence of numbers (equivalent to Python's `range()`) is extremely simple.

### The Colon Operator `:`
To generate sequences of integers in steps of 1:

```r
# Generate integers from 1 to 5
epochs <- 1:5
print(epochs) # 1 2 3 4 5

# Generate integers from 10 down to 6
countdown <- 10:6
print(countdown) # 10 9 8 7 6
```

### The `seq()` Function
For more control (e.g., custom step increments), use the `seq()` function:

* `seq(from, to, by)`: Generates sequence from a number to a number by a step increment.
* `seq(from, to, length.out)`: Generates sequence divided into a specific number of equal parts.

```r
# Generate numbers from 0 to 1 with an increment of 0.2
prob_thresholds <- seq(from = 0, to = 1, by = 0.2)
print(prob_thresholds) # 0.0 0.2 0.4 0.6 0.8 1.0

# Generate 5 equally spaced numbers between 10 and 20
grid <- seq(from = 10, to = 20, length.out = 5)
print(grid) # 10.0 12.5 15.0 17.5 20.0
```

---

## Hands-on Exercises

### Exercise 1: Creating and Reading a Named List (Warmup)
Create a named list `course` storing:
* `code = "DATASCI 306"`
* `credits = 4L`
* `is_open = TRUE`

Write R code to:
1. Build the `course` list.
2. Access and print `code` using `$` and `credits` using `[["credits"]]`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
course <- list(
  code = "DATASCI 306",
  credits = 4L,
  is_open = TRUE
)

print(course$code)         # "DATASCI 306"
print(course[["credits"]]) # 4
```
</details>

---

### Exercise 2: Parsing Model Metrics with `[ ]` vs. `[[ ]]` (Basic)
You have an unnamed model summary list: `summary_list <- list("Logistic Regression", 0.88, 12L)`.
Write R code to:
1. Extract the number of iterations (the third element) using `[[ ]]` to get the **actual value**.
2. Multiply this value by 2 and print it.
3. Extract the algorithm name (first element) as a **sub-list** using `[ ]` and print its `class()` to confirm it is `"list"`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
summary_list <- list("Logistic Regression", 0.88, 12L)

# Get the actual value
iterations <- summary_list[[3]]
print(iterations * 2) # 24

# Get as sub-list
algo_sub <- summary_list[1]
print(class(algo_sub)) # "list"
```
</details>

---

### Exercise 3: Generating Threshold Sequences (Applied)
In statistical modeling, you often test classifiers across evenly spaced thresholds.
Write R code to:
1. Use `:` to generate epoch numbers from `1` to `8`.
2. Use `seq(from, to, by)` to generate percentiles from `0` to `100` in steps of `25`.
3. Use `seq(from, to, length.out)` to generate `6` evenly spaced probabilities between `0` and `1` (inclusive).
4. Print all three sequences.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
epochs <- 1:8
percentiles <- seq(from = 0, to = 100, by = 25)
probabilities <- seq(from = 0, to = 1, length.out = 6)

print(epochs)        # 1 2 3 4 5 6 7 8
print(percentiles)   # 0 25 50 75 100
print(probabilities) # 0.0 0.2 0.4 0.6 0.8 1.0
```
</details>

---

### Exercise 4: Working with Vectors Inside a List (Intermediate)
Suppose a student record stores a vector of quiz scores inside a named list:
`student <- list(name = "Maya", quizzes = c(84, 91, 78, 95, 88), passed = TRUE)`

Write R code to:
1. Extract Maya's quiz vector using `$` and compute her average score (`mean()`) and highest score (`max()`).
2. Extract only her 2nd and 4th quiz scores (`student$quizzes[c(2, 4)]`).
3. Add a new named element `average` to `student` (`student$average <- ...`) and print `student$average`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
student <- list(name = "Maya", quizzes = c(84, 91, 78, 95, 88), passed = TRUE)

avg_score <- mean(student$quizzes)
top_score <- max(student$quizzes)
selected_quizzes <- student$quizzes[c(2, 4)]

student$average <- avg_score

print(paste("Average:", avg_score, "| Top score:", top_score))
print(selected_quizzes) # 91 95
print(student$average)  # 87.2
```
</details>

---

### Exercise 5: Nested Experiment Tracker (Challenge)
You ran two machine learning models and want to store both runs inside a single **nested list** called `experiments`:
* `run1`: `list(model = "Logistic", epochs = 1:5, loss = c(0.68, 0.55, 0.48, 0.43, 0.40))`
* `run2`: `list(model = "Random Forest", epochs = 1:5, loss = c(0.60, 0.45, 0.35, 0.29, 0.25))`

Write R code to:
1. Build the nested list `experiments <- list(run1 = ..., run2 = ...)`.
2. Extract the final (5th) loss value of each model (`experiments$run1$loss[5]` and `experiments$run2$loss[5]`).
3. Compute the loss improvement from `run1` to `run2` (`final_loss_1 - final_loss_2`) and print both final losses and the improvement using `paste()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
experiments <- list(
  run1 = list(model = "Logistic", epochs = 1:5, loss = c(0.68, 0.55, 0.48, 0.43, 0.40)),
  run2 = list(model = "Random Forest", epochs = 1:5, loss = c(0.60, 0.45, 0.35, 0.29, 0.25))
)

final_loss_1 <- experiments$run1$loss[5]
final_loss_2 <- experiments$run2$loss[5]
improvement <- final_loss_1 - final_loss_2

print(paste("Run 1 final loss:", final_loss_1, "| Run 2 final loss:", final_loss_2))
print(paste("Random Forest reduced final loss by:", improvement))
```
</details>
