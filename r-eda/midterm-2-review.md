# Midterm 2 Review
## Practice Questions & Solutions

---

# Exam Reference Guide

Here are some functions you may be using in this exam:

### 1. String & Regex Functions (`stringr`)
* `str_length()`, `str_flatten()`, `str_c()`, `str_trim()`, `str_locate()`
* `str_extract()`, `str_extract_all()`, `str_sub()`, `str_split()`, `str_starts()`, `str_detect()`, `str_view()`

### 2. Date & Time Functions (`lubridate`)
* **Current & Parsing**: `today()`, `now()`, `mdy()`, `ymd()`, `dmy()`, `mdy_hms()`, `ymd_hm()`, `ymd_hms()`
* **Durations & Periods**: `as.duration()`, `as.integer()`, `ddays()`, `days()`, `months()`, `dmonths()`, `years()`, `dyears()`
* **Components**: `wday()`, `yday()`, `day()`, `month()`, `year()`, `hour()`, `minute()`, `second()`

---

# Question 1: Character Classes in Regex (`str_view`)

Which string would be excluded from any match with this regex command?

```r
library(tidyverse)
str_view(c("banana", "peach", "case", "pineapple"), "[be]a")
```

### Solution

<pre>
"case"
</pre>

### Explanation & Diagnosis
* `[be]a` matches either `"ba"` or `"ea"`.
* `"banana"` contains `"ba"`, `"peach"` contains `"ea"`, and `"pineapple"` contains `"ea"`.
* `"case"` contains neither `"ba"` nor `"ea"`, so it is excluded.

---

# Question 2: Translating `dplyr` Filter & Select to SQL

Write the SQL equivalent of this `dplyr` query:

```r
flights |> filter(month == 3, dep_delay >= 10) |> select(tailnum, month, dep_delay)
```

### Solution

<pre>
SELECT tailnum, month, dep_delay FROM flights WHERE month = 3 AND dep_delay >= 10
</pre>

### Explanation & Diagnosis
* `select(tailnum, month, dep_delay)` maps to `SELECT tailnum, month, dep_delay`.
* Multiple comma-separated conditions inside `filter(...)` are combined with `AND` in SQL `WHERE`, and R's `==` becomes `=` in SQL.

---

# Question 3: Word Character Class (`\\w`)

What characters does `\\w` match in a regular expression?

### Solution

* All digits from `0` through `9`
* All uppercase and lowercase letters (`A–Z`, `a–z`)
* The underscore character (`_`)

### Explanation & Diagnosis
* `\\w` represents a word character (`[A-Za-z0-9_]`), so it does **not** match periods (`.`) or special characters such as `$`, `*`, or `@`.

---

# Question 4: Extracting Email Addresses with Regex

Extract all email addresses from a given text string. The text string might contain multiple email addresses and may be interspersed with other characters. Write a regex to extract the email addresses as given below in the result. **Study the extracted output addresses carefully to construct your pattern.**

```r
my_input <- "Contact us at support@example.com for assistance, or email sales@example.co.uk if you have questions. You can also reach marketing@subdomain.example.org. Invalid email: test@.com"
```

Expected output:

<pre>
[[1]]
[1] "support@example.com"
[2] "sales@example.co.uk"
[3] "marketing@subdomain.example.org"
</pre>

### Solution Code

```r
str_extract_all(my_input, "\\w+@\\w+([.]\\w+)+")
```

### Explanation & Diagnosis
* `\\w+@\\w+` matches the local username, `@`, and the first domain label (ensuring `test@.com` does not match).
* `([.]\\w+)+` matches one or more `.segment` parts so multi-part domains like `.co.uk` and `subdomain.example.org` are captured in full.

---

# Question 5: Translating `filter()` + `summarize(n = n())` to SQL

Write the SQL equivalent of this `dplyr` query:

```r
mpg |> filter(cyl %in% c(4, 8)) |> summarize(n = n())
```

### Solution

<pre>
SELECT count(*) FROM mpg WHERE cyl IN (4, 8)
</pre>

---

# Question 6: Filtering the `fruit` Vector by Starting Letters

Using the `fruit` vector from `stringr` studied in lectures, write an expression to get those fruits that start with the letter `'a'` or `'c'`. *Hint: `str_starts` might be helpful.*

### Solution Code

```r
fruit[str_starts(fruit, 'a|c')]

# Alternative approaches:
fruit[str_detect(fruit, '^[ac]')]
fruit[str_starts(fruit, '^[ac]')]
```

---

# Question 7: Backreferences in Regex (`fruit` Vector)

Using the same `fruit` vector, retrieve all the names whose last few characters match the pattern below:
* Any character (this character is captured).
* Followed by an exact repetition of that captured character.
* Followed by any single character.
* End of the string.

Expected output:

<pre>
 [1] "bilberry"          "blackberry"        "blueberry"         "boysenberry"
 [5] "cherry"            "cloudberry"        "cranberry"         "elderberry"
 [9] "goji berry"        "gooseberry"        "huckleberry"       "mulberry"
[13] "purple mangosteen" "raspberry"         "salal berry"       "strawberry"
[17] "tamarillo"
</pre>

### Explanation & Diagnosis
* Notice all extracted strings end with a repeated character pair (`rry`, `een`, `llo`, etc.) followed by a single character at the end of the string.
* `(.)` captures any character into group 1, `\\1` matches that exact same character again, `.` matches any single character, and `$` anchors to the end of the string.

### Solution Code

```r
fruit[str_detect(fruit, '(.)\\1.$')]
```

---

# Question 8: Translating `group_by()`, `summarize()`, and `filter()` (`HAVING`) to SQL

Write the SQL equivalent of this `dplyr` query. *Hint: You can get the mean value using the `AVG` function in SQL.*

```r
mpg |> group_by(manufacturer) |> summarize(avg_hwy = mean(hwy)) |> filter(avg_hwy > 30)
```

Expected output:

<pre>
# A tibble: 1 × 2
  manufacturer avg_hwy
  &lt;chr&gt;          &lt;dbl&gt;
1 honda           32.6
</pre>

### Solution Code

```r
q('SELECT manufacturer, avg(hwy) AS avg_hwy FROM mpg GROUP BY manufacturer HAVING avg_hwy > 30')
```

*(Note: Filtering on an aggregated column after `GROUP BY` uses `HAVING` rather than `WHERE` in SQL.)*

---

# Question 9: Translating `count()`, `arrange()`, and `head()` to SQL

Write the SQL equivalent of this `dplyr` query:

```r
mpg |> count(manufacturer, model) |> arrange(-n) |> head(10)
```

Expected output:

<pre>
# A tibble: 10 × 3
   manufacturer model                  n
   &lt;chr&gt;        &lt;chr&gt;              &lt;int&gt;
 1 dodge        caravan 2wd             11
 2 dodge        ram 1500 pickup 4wd     10
 3 dodge        dakota pickup 4wd        9
 4 ford         mustang                  9
 5 honda        civic                    9
 6 volkswagen   jetta                    9
 7 audi         a4 quattro               8
 8 jeep         grand cherokee 4wd       8
 9 subaru       impreza awd              8
10 audi         a4                       7
</pre>

### Solution

<pre>
SELECT manufacturer, model, count(*) AS n
FROM mpg
GROUP BY manufacturer, model
ORDER BY count(*) DESC
LIMIT 10
</pre>

---

# Question 10: Splitting a Delimited String

Write an expression to split the given string below into individual values:

```r
my_string <- "LAX;SFO;LAS;SFO;LAX;SNA;LAS;SFO;LAX;LAX;SEA;SFO;SFO;LAX;SEA"
```

Expected output:

<pre>
[[1]]
 [1] "LAX" "SFO" "LAS" "SFO" "LAX" "SNA" "LAS" "SFO" "LAX" "LAX" "SEA"
[12] "SFO" "SFO" "LAX" "SEA"
</pre>

### Solution Code

```r
str_split(my_string, ";")
```

---

# Question 11: Parsing Timestamps and Counting Daily Traffic

Analyze the provided website visitor timestamp data (stored in the `df` tibble) using `dplyr` to determine website traffic for each day of the month and display the count in descending order as shown below. *Note: the given timestamp is a `chr` datatype.*

Provided `df` tibble:

```r
df <- tibble::tibble(
  visit = c(
    "2024-03-01 10:30:00", "2024-03-01 14:45:00", "2024-03-01 17:20:00",
    "2024-03-02 09:00:00", "2024-03-02 10:15:00", "2024-03-02 14:30:00", "2024-03-02 22:00:00",
    "2024-03-03 11:00:00", "2024-03-03 16:45:00",
    "2024-03-08 10:00:00", "2024-03-08 15:30:00",
    "2024-03-09 11:30:00", "2024-03-09 18:00:00",
    "2024-03-10 09:45:00", "2024-03-10 12:15:00"
  )
)
```

Expected output:

<pre>
  month   day     n
  &lt;dbl&gt; &lt;int&gt; &lt;int&gt;
1     3     2     4
2     3     1     3
3     3     3     2
4     3     8     2
5     3     9     2
6     3    10     2
</pre>

### Solution Code

```r
df |>
  mutate(visit = ymd_hms(visit), day = day(visit), month = month(visit)) |>
  count(month, day) |>
  arrange(-n)
```

---

# Question 12: Extracting Phone Numbers with Regex

Write a regular expression that extracts all phone numbers from the string `my_string`. Use the `my_string` variable in your expression.

```r
my_string <- "You can reach us at (123) 456-7890 for assistance, or call (987) 654-3210 for sales."
```

Expected output:

<pre>
[[1]]
[1] "(123) 456-7890" "(987) 654-3210"
</pre>

### Solution Code

```r
str_extract_all(my_string, pattern = "\\(\\d{3}\\) \\d{3}-\\d{4}")

# To highlight matches visually with str_view:
str_view(my_string, pattern = "\\(\\d{3}\\) \\d{3}-\\d{4}")
```

### Explanation & Diagnosis
* Parentheses `(` and `)` are regex grouping metacharacters, so they must be escaped as `\\(` and `\\)` to match literal parentheses.
* `\\d{3}` matches 3 digits and `\\d{4}` matches 4 digits.
* `str_extract_all()` returns the list output `[[1]]`, whereas `str_view()` highlights the matched phone numbers in place.

---

# Question 13: Negated Character Classes & Quantifiers (`fruit` Vector)

Using the same `fruit` vector used in lectures, retrieve all the names that:
* Do **not** start with letters `'a'`, `'m'`, or `'n'`,
* Have at least 3 letters and a maximum of 5 letters after the first letter, and
* End in the letter `'e'`.

### Solution Code

```r
str_view(fruit, pattern = "^[^amn]\\w{3,5}e$\\b")

# Or return the matching fruit names as a character vector:
str_subset(fruit, pattern = "^[^amn]\\w{3,5}e$")
```

### Explanation & Diagnosis
* `^[^amn]` asserts the start of the string (`^`) followed by any single character not in `{a, m, n}`.
* `\\w{3,5}` matches 3 to 5 word characters after the first letter.
* `e$` ensures the name ends with `'e'`.

---

# Question 14: Distinct Counts per Group in SQL (`HAVING`)

Write the SQL equivalent of this `dplyr` query. Assume there is a `q()` function to run the query.

```r
flights |>
  group_by(origin) |>
  summarize(n = n_distinct(dest)) |>
  filter(n > 70)
```

### Solution Code

```r
q("SELECT origin, count(distinct dest) AS n FROM flights GROUP BY origin HAVING n > 70")
```

### Explanation & Diagnosis
* `n_distinct(dest)` translates to `count(distinct dest)` in SQL.
* Filtering on the aggregated count `n > 70` after `GROUP BY origin` requires `HAVING n > 70`.

---

# Question 15: Custom Function with `purrr::map()` and `unlist()`

You are given a vector `my_fruits`. Apply a `map` function to each element of `my_fruits` to return a vector of the fruit name itself and its length. Define a helper function to return this two-element vector, and pipe the `map` expression to `unlist()` to get the desired output.

```r
my_fruits <- c('apple', 'orange', 'pineapple')
```

Expected output:

<pre>
[1] "apple"     "5"
[3] "orange"    "6"
[5] "pineapple" "9"
</pre>

### Solution Code

```r
my_fruits <- c('apple', 'orange', 'pineapple')

my_function <- function(x) {
  c(x, str_length(x))
}

map(my_fruits, my_function) |> unlist()
```

### Explanation & Diagnosis
* `my_function(x)` returns a 2-element character vector `c(x, str_length(x))` (R coerces the integer length to character when combined with `x`).
* `map(my_fruits, my_function)` returns a list of 3 two-element vectors, and `unlist()` flattens them into a single 6-element character vector.

---

# Question 16: Analyzing Retail Revenue with `stringr` and `dplyr`

You are a data analyst for an online retailer and have been given a tibble of recent sales data, `sales_df`. The `product_sku` column encodes the product category as its first three letters.

Analyze `sales_df` using `dplyr` and `stringr` to:
1. Extract the three-letter category code from `product_sku`,
2. Group the data by this new `category`,
3. Calculate `total_revenue` as the sum of `price` for each group, and
4. Arrange the result in descending order to show the most profitable categories first.

Provided data (`sales_df`):

<pre>
# A tibble: 8 × 2
  product_sku price
  &lt;chr&gt;       &lt;dbl&gt;
1 ELE-98345   599
2 BOK-54321    25.5
3 ELE-76543  1200
4 CLO-11223    49.9
5 BOK-98765    15
6 TOY-45678    35
7 CLO-44556    75.9
8 ELE-12345   850
</pre>

Desired output:

<pre>
# A tibble: 4 × 2
  category total_revenue
  &lt;chr&gt;            &lt;dbl&gt;
1 ELE             2649
2 CLO              125.8
3 BOK               40.5
4 TOY               35
</pre>

### Solution Code

```r
sales_df <- tibble::tribble(
  ~product_sku, ~price,
  "ELE-98345",   599,
  "BOK-54321",    25.5,
  "ELE-76543",  1200,
  "CLO-11223",    49.9,
  "BOK-98765",    15,
  "TOY-45678",    35,
  "CLO-44556",    75.9,
  "ELE-12345",   850
)

sales_df |>
  mutate(category = str_sub(product_sku, 1, 3)) |>
  group_by(category) |>
  summarise(total_revenue = sum(price)) |>
  arrange(desc(total_revenue))
```
