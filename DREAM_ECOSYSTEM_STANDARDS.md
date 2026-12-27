# Dream ecosystem standards

This document puts the standards of every Dream package in one place. It covers code, API design, errors, tests, docs, releases. Use it to write a change and to review one.

Each rule has a number, so a review can say "breaks 3.2". Most rules have four parts: the rule, why it exists, a counterexample and a correct example. When an older page in a Dream repo says something else, this document is right.

**The written standard decides.** Some older code does not follow these rules yet. That code is not an exception, an example to copy, or a reason to question a rule. Write new code to the standard. When you change older code, bring the part that you change up to the standard. To change a rule, propose the change to the standard itself.

**About the examples.** Every Gleam block compiles on Gleam 1.19.2 with Dream Test 3.1.0, counterexamples included. The exceptions are the samples inside a doc comment (10.1) or a Markdown block (10.3), which were not compiled. Some blocks are partial: they use types such as `Cookie` and `Order` from an imagined shop app, and they leave out function bodies with `todo`. They also leave out doc comments, and the examples in doc comments. In a real package, none of that is allowed. Each block there is a copy of a tested file (rule 10.3).

## Table of contents

1. [The ten rules to know first](#1-the-ten-rules-to-know-first)
2. [Principles](#2-principles)
3. [Functions and control flow](#3-functions-and-control-flow)
4. [Names](#4-names)
5. [Imports and modules](#5-imports-and-modules)
6. [Errors](#6-errors)
7. [The public API](#7-the-public-api)
8. [API design](#8-api-design)
9. [Tests](#9-tests)
10. [Documentation](#10-documentation)
11. [Processes and Erlang code](#11-processes-and-erlang-code)
12. [Commits, CI and releases](#12-commits-ci-and-releases)
13. [Apps built on Dream](#13-apps-built-on-dream)
14. [Review checklist](#14-review-checklist)
15. [Sources](#15-sources)

## 1. The ten rules to know first

These ten catch most problems.

1. Never put a `case` inside a `case`. Move the inner one to a named function. (3.1)
2. No closures or anonymous functions in `src`. A capture is allowed only when you pass it straight on. (3.2)
3. Never drop an error reason. (6.1)
4. Name functions `{verb}_{noun}`, with full words. (4.1, 4.3)
5. Import names unqualified. Qualify only on a clash. (5.1)
6. The subject is the first argument, so every call works in a pipe. (8.1)
7. Hidden code goes under `src/<package>/internal/`. (5.4)
8. Tests try to make the code fail. One friendly test is not enough. (9.7)
9. Each test is its own `it`, with Arrange when it sets something up, then Act and Assert, and one matcher assertion. (9.2, 9.4)
10. Every code block in the docs is a copy of a tested file. (10.3)

Fix the cause of a problem, never the symptom. If the correct fix is not possible, stop and ask. Do not ship a workaround.

## 2. Principles

### 2.1 Dream is a library, not a framework

Give users pieces that they put together. Do not decide how their app works. Each package also works without the others.

### 2.2 Explicit is better than implicit

If something happens, a reader can see it in the code. There is no global state, no hidden registration, no configuration that acts by itself.

❌ **Counterexample:** `main` does not show the port, the address or the routes.

```gleam
pub fn main() -> Nil {
  start_app()
}

fn start_app() -> Nil {
  server()
  |> router(create_router())
  |> bind("0.0.0.0")
  |> listen(8080)
}
```

✅ **Correct:**

```gleam
pub fn main() -> Nil {
  server()
  |> router(create_router())
  |> bind("localhost")
  |> listen(3000)
}
```

### 2.3 Simple is better than clever

Write the plainest code that does the job. Before you add a function or a concept, look for an existing one that does the job. Solve the problem that you have. Make an abstraction when you have three examples of it, not one.

### 2.4 Make the wrong state impossible

Choose types that cannot hold a wrong value. That is better than a check that finds the wrong value later.

❌ **Counterexample:** a paid order can have no payment date, and an unpaid order can have one.

```gleam
import gleam/option.{type Option}

pub type Order {
  Order(id: Int, is_paid: Bool, paid_on: Option(String))
}
```

✅ **Correct:** only a paid order has a date.

```gleam
pub type Order {
  UnpaidOrder(id: Int)
  PaidOrder(id: Int, paid_on: String)
}
```

## 3. Functions and control flow

### 3.1 Never nest `case`

Use one `case` in a function. Move inner logic to a named function, or use `use` with `result.try`.

**Why:** nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.

❌ **Counterexample:**

```gleam
pub fn describe_payment(latest: Option(Order)) -> String {
  case latest {
    None -> "no order"
    Some(order) ->
      case order.paid {
        True -> "paid"
        False -> "open"
      }
  }
}
```

✅ **Correct:**

```gleam
pub fn describe_payment(latest: Option(Order)) -> String {
  case latest {
    None -> "no order"
    Some(order) -> describe_order_payment(order)
  }
}

fn describe_order_payment(order: Order) -> String {
  case order.paid {
    True -> "paid"
    False -> "open"
  }
}
```

✅ **Also correct:** `use` for steps that can each fail.

```gleam
import gleam/result.{try}

pub fn load_receipt(
  id: Int,
  connection: Connection,
) -> Result(Receipt, ShopError) {
  use order <- try(load_order(id, connection))
  use payment <- try(load_payment(order, connection))
  Ok(Receipt(order: order, payment: payment))
}
```

Two values can also share one `case`: `case user, order { ... }`.

### 3.2 No closures or anonymous functions in `src`

Every function in library code has a name and sits at the top level. Everything that it needs is a parameter.

**Why:** a closure hides what the code depends on. The signature does not show it, and a test cannot replace it. A named function is searchable, and it has a useful name in a stack trace.

❌ **Counterexample:** the type `fn(Order) -> Bool` does not show that the result depends on `limit`.

```gleam
pub fn create_limit_check(limit: Int) -> fn(Order) -> Bool {
  fn(order: Order) { order.total <= limit }
}
```

✅ **Correct:**

```gleam
pub fn is_within_limit(order: Order, limit: Int) -> Bool {
  order.total <= limit
}
```

❌ **Counterexample:** logic in an anonymous function.

```gleam
import gleam/list.{map}

pub fn format_order_labels(orders: List(Order)) -> List(String) {
  map(orders, fn(order) { "#" <> int.to_string(order.id) })
}
```

✅ **Correct:**

```gleam
import gleam/int.{to_string}
import gleam/list.{map}

pub fn format_order_labels(orders: List(Order)) -> List(String) {
  map(orders, format_order_label)
}

fn format_order_label(order: Order) -> String {
  "#" <> to_string(order.id)
}
```

**A capture is allowed when you pass it straight to another function.** A capture is a call with `_` in place of one argument, such as `discount_order(_, percent)`. Use it when each step needs one more value.

**Why:** it can hold no logic. It calls one named function, and the reader sees every value that it uses at the place where it is used.

✅ **Correct:**

```gleam
import gleam/list.{map}

pub fn discount_orders(orders: List(Order), percent: Int) -> List(Order) {
  map(orders, discount_order(_, percent))
}

fn discount_order(order: Order, percent: Int) -> Order {
  Order(..order, total: order.total * { 100 - percent } / 100)
}
```

Do not return a capture or keep it in a variable. Then it is a closure: the place that calls it does not show the value that it holds.

❌ **Counterexample:** the caller gets a function and cannot see the percent in it.

```gleam
pub fn create_discount(percent: Int) -> fn(Order) -> Order {
  discount_order(_, percent)
}

fn discount_order(order: Order, percent: Int) -> Order {
  Order(..order, total: order.total * { 100 - percent } / 100)
}
```

**The exceptions.** A closure is allowed in `src` only in these cases:

1. **Process start.** A new process gets its first values only through the function that it runs.
2. **A stored callback**, when the framework stores a function now and calls it later.
3. **A library outside Dream** that accepts only a function of one fixed shape. Add a comment that says why.

In each case, the body is exactly one call to a named function.

```gleam
import gleam/erlang/process.{type Pid, type Subject, send, spawn}

pub fn start_counter(result: Subject(Int), limit: Int) -> Pid {
  spawn(fn() { send_count(result, limit) })
}

fn send_count(result: Subject(Int), limit: Int) -> Nil {
  send(result, limit * 2)
}
```

`use` is allowed. Test files can use `fn() { ... }` for the body of an `it`.

### 3.3 One job for each function

A function does one thing. It has one of these two shapes:

- **It only routes.** Its whole body is one `case`, and each branch is one expression: a value or a call. It can have any number of branches, because it makes one choice.
- **It does work.** Then it has at most two paths: the case that works and the case that fails.

A path is the function itself, plus one for each extra branch of a `case`, each `&&` and each `||`. When a function that does work has three paths, move the choice into a function of its own, and call it.

❌ **Counterexample:** it calculates the days, and it also chooses between three texts.

```gleam
import gleam/int.{to_string}

pub fn format_delivery(hours: Int) -> String {
  let days = hours / 24
  case days {
    0 -> "Today"
    1 -> "Tomorrow"
    _ -> "In " <> to_string(days) <> " days"
  }
}
```

✅ **Correct:** one function calculates, and the other one only routes.

```gleam
import gleam/int.{to_string}

pub fn format_delivery(hours: Int) -> String {
  format_days(hours / 24)
}

fn format_days(days: Int) -> String {
  case days {
    0 -> "Today"
    1 -> "Tomorrow"
    _ -> "In " <> to_string(days) <> " days"
  }
}
```

About 20 lines is normal. Look again at a function of more than 40 lines. Keep pure logic apart from code that reads files, calls a network or uses a database.

### 3.4 Few parameters

Look again when a function has three or more parameters, or two of the same type. Use labels, or a record with named fields.

**Why:** a caller can swap two values of the same type, and the code still compiles.

❌ **Counterexample:** which number is the timeout?

```gleam
pub fn run_jobs(jobs: List(String), limit: Int, timeout: Int) -> Nil {
  todo
}

pub fn example() -> Nil {
  run_jobs(["report"], 5000, 4)
}
```

✅ **Correct:**

```gleam
pub type JobConfig {
  JobConfig(max_concurrency: Int, timeout_ms: Int)
}

pub fn run_jobs(jobs: List(String), config: JobConfig) -> Nil {
  todo
}

pub fn example() -> Nil {
  ["report"]
  |> run_jobs(JobConfig(max_concurrency: 4, timeout_ms: 5000))
}
```

### 3.5 Return values, not functions

A function takes plain arguments and returns a value. It does not return a function for the caller to chain. This keeps every call usable in a pipe.

### 3.6 No warnings

Code compiles with zero warnings. Do not hide an unused variable with `_`. Decide which case it is:

- The value must do something. Write the missing code.
- The value is not needed. Remove it from the signature and from each caller.

Use `_name` only when an interface that you do not control needs the parameter.

### 3.7 No `panic`, `let assert`, `assert`, `todo` or `echo` in `src`

Each one is a rule of its own, with its own reason. A team can turn off one and keep the others.

| Do not use | Why | Use in its place |
| --- | --- | --- |
| `panic` | It stops the program of the user | Return a `Result` |
| `let assert` | It crashes when the value has another shape | `case`, and return a `Result` |
| `assert` | It crashes when the condition is false | Return a `Result` |
| `todo` | It crashes when somebody calls the function | Write the code, or leave the function out |
| `echo` | It is for debugging. It prints the file and the line into the program of the user, and Gleam refuses to publish it | Remove it. For real output, use `io.println` |

Return a `Result`, because a caller can handle that. Nobody can handle a crash in a library that they did not write.

### 3.8 Format

Run `gleam format`. Do not argue with it. Code in docs, issues and reviews has the same layout: one pipe step on each line.

## 4. Names

### 4.1 Functions are `{verb}_{noun}`

The verb says what happens. The noun says what it happens to. Each verb has one job:

| Prefix | Job | Use another when |
| --- | --- | --- |
| `create_` | Make a new value directly | It ends a builder: `build_` |
| `build_` | Finish a builder | There is no builder: `create_` |
| `get_` | Get a part out of a value: an item from a collection, or a property of one item | It reads storage: `load_` |
| `walk_` | Visit every part of a nested value or a folder, at every level | It is one known part: `get_` |
| `find_` | Search a value and give what matches | You know which part it is: `get_`. It reads storage: `load_`. It needs exactly one match and refuses with a reason: `validate_` |
| `count_` | Count the parts of a value that match | The value already holds the number: `get_` |
| `compare_` | Give the order of two values, or how they differ | The answer is yes or no: `is_`. One side is a pattern: `match_` |
| `set_` | Replace a value | Duplicates are allowed: `add_` |
| `add_` | Add, and keep what is there | It replaces: `set_` |
| `remove_` | Remove by key | |
| `omit_` | Give the value without the parts that match a test | The caller names the one part by its key: `remove_`. The parts are at the start or the end: `trim_` |
| `trim_` | Cut a known piece off the start or the end of a text or a list | The parts can be anywhere: `omit_` |
| `sort_` | Give the same items in another order | It leaves items out: `omit_`, `find_`. It gives one part: `get_` |
| `apply_` | Change a value by a second value that describes the changes: edits, a move, exceptions, a migration | You give the new value itself: `set_`. It only starts work: `run_` |
| `split_` | Cut one value into its parts, in order | The parts become a type: `parse_` |
| `join_` | Put path parts into one path | It is text for people: `format_` |
| `parse_` | Text or bytes to a type | Both sides are types: `convert_` |
| `format_` | A type to text for people | It is for storage: `serialize_` |
| `serialize_`, `deserialize_` | To and from a storage or wire format | It is for display: `format_` |
| `convert_{a}_to_{b}` | Between types of different libraries | It is short and clear: `{a}_to_{b}` |
| `{a}_to_{b}` | A clear conversion, `status_to_code` | |
| `is_` | A state of one item, gives `Bool` | It asks what something contains: `has_` |
| `has_` | Something is present, gives `Bool` | It asks about a state: `is_` |
| `validate_` | A full check, gives a `Result` with reasons | `Bool` is enough: `is_` |
| `require_` | Go on with the next step only when a condition holds, and end with the error when it does not. Takes the next step, for `use` | It gives the result and runs no next step: `validate_` |
| `match_` | Test a value against a pattern | It sends a request on: `route_` |
| `route_` | Send a request to its handler | It does the work: `handle_` |
| `handle_` | Process a request | |
| `handle_{noun}_error` | Turn an error into a result or a response | It tries again: `recover_from_` |
| `recover_from_` | Retry, or use a fallback | |
| `authenticate_` | Who is this? | What can they do: `authorize_` |
| `authorize_` | Can they do this? | It is one flag: `check_{noun}_permission` |
| `start_` | Start something that keeps running | It ends in the call: `run_` |
| `run_` | Do work that ends in the call | It keeps running: `start_` |
| `stop_` | Stop now | It cleans up first: `shutdown_` |
| `shutdown_` | Stop with cleanup | It stops now: `stop_` |
| `init_` | Prepare a resource | It starts a process: `start_` |
| `load_`, `save_` | Read and write storage | It is memory: `get_`, `store_` |
| `print_` | Write text to standard output or standard error | It writes storage: `save_`. It makes the text: `format_` |
| `store_` | Keep in memory or a cache | It is storage: `save_` |
| `restore_` | Bring back from a backup | It is current data: `load_` |
| `delete_` | Remove from storage | It is memory: `remove_` |
| `copy_` | Copy from storage to storage | The caller holds the value: `save_` |
| `{type}_response` | A response of one content type | |
| `{rule}` | A rule of Dream Quality, named as the rule in snake case: `no_nested_case` for `NoNestedCase` | It makes any other value: `create_` |

Use a listed prefix when it has the job. When none does, follow 4.8. Do not bend a listed prefix to a job that it does not have.

**The noun shows how many.** A verb says nothing about how many items come back. When a function gives more than one item, its noun is plural, where the word has a plural: `find_imports` and `load_orders` give a list, `find_import` and `load_order` give one. This is true for each verb of the table. The return type is the proof for the compiler. The plural is for the reader of the call.

❌ **Counterexample:** `list_` and `check_` take jobs that `load_` and `authorize_` have.

```gleam
pub fn list_orders(connection: Connection) -> Result(List(Order), ShopError)

pub fn check_refund(user: User, order: Order) -> Result(Nil, ShopError)
```

✅ **Correct:**

```gleam
pub fn load_orders(connection: Connection) -> Result(List(Order), ShopError)

pub fn authorize_refund(user: User, order: Order) -> Result(Nil, ShopError)
```

**Two exceptions.**

- A builder step can be one word, because the builder gives the context: `method(Get)`, `path("/")`, `host("api.example.com")`.
- A factory can be the noun alone when only one thing can be meant: `router()`, `not_found()`. `user()` is wrong, because it can mean create or load.

**A function named as the value that it gives.** A function can have the name of its value, with no verb, when all four are true:

1. **It gives the thing itself.** The return type is one type. It is not a `Result`, an `Option` or a list, so the function cannot fail and cannot give nothing.
2. **The name says which thing.** One of these two:
   - The name ends with the last word of the return type: `json_response` gives a `Response`, `problem_decoder` gives a `Decoder(Problem)`, `max_depth_setting` gives an `IntSetting`.
   - The value holds its own name, and the function has that name in snake case: `no_nested_case` gives the rule `NoNestedCase`.
3. **It only makes the value.** Its parameters set the value up. It reads nothing from storage, starts nothing and changes nothing.
4. **Every function of the package that gives this type has the same form.** A package does not have `json_response` and `create_html_response`. The one exception is the general maker: a function with a verb whose noun is the name of the type, such as `create_rule` for `Rule`, builds any value of the type from its parts, and it does not break the group. A function that takes a value of the type as its first argument and gives it back changed, such as `set_why` for `Rule`, makes no value, so it does not break the group either.

**Why:** such a function is a named value. A caller lists it next to others of its kind, as the rules of a rule file or the responses of a controller, and reads the list. `create_` on each line tells the reader nothing that the name does not already say. The four conditions keep the form for values. A function that does work, can fail, or gives a different kind of thing keeps its verb.

The rows `{type}_response` and `{rule}` of the table are two uses of this rule.

A tool can prove conditions 1 and 4, and the first form of condition 2. The second form of condition 2 and condition 3 are checks for a reader. A tool also leaves to a reader a name of one word, a function with no parameter, and a function whose return type it cannot read for certain.

❌ **Counterexample:** the first can fail, so it does work. The second does not say which thing it gives.

```gleam
pub fn user_decoder(json: String) -> Result(User, DecodeError)

pub fn strict() -> Rule
```

✅ **Correct:**

```gleam
pub fn parse_user(json: String) -> Result(User, DecodeError)

pub fn user_decoder() -> Decoder(User)

pub fn no_nested_case(max_depth max_depth: Int) -> Rule
```

### 4.2 Do not repeat the module name

The module already gives the context.

**Name a module in `src` after its subject, not after a verb.** Use `price`, not `format`. A function name starts with a verb (4.1), so in `format.gleam` the correct name `format_price` would repeat the module name.

❌ **Counterexample:** in `router.gleam`

```gleam
pub fn router_add_route(router: Router, path: String) -> Router
```

✅ **Correct:** in `router.gleam`

```gleam
pub fn add_route(router: Router, path: String) -> Router
```

**Reading a property is also `{verb}_{noun}`.** Use `get_` with the thing and its property. Do not use `{noun}_name`, `{noun}_value` or `{noun}_{property}`.

**Why:** one rule covers every function. The name also says what it reads when it is imported unqualified. A bare `name` does not, and two modules cannot both give a file a function called `name`.

❌ **Counterexample:** in `cookie.gleam`, these names have no verb and repeat the module name.

```gleam
pub fn cookie_name(cookie: Cookie) -> String

pub fn cookie_value(cookie: Cookie) -> String
```

✅ **Correct:**

```gleam
pub fn get_cookie_name(cookie: Cookie) -> String

pub fn get_cookie_value(cookie: Cookie) -> String
```

When a lookup would need the same name, the lookup says what it searches by:

```gleam
pub fn get_cookie_value_by_name(
  cookies: List(Cookie),
  name: String,
) -> Option(String)
```

**One exception:** a clear conversion, `{from}_to_{to}`, can start with the module name when its first argument is the module's own type. `vector_to_list(vector)` in `vector.gleam` is correct.

A private function can repeat the module name, because nobody outside the file sees it. It still starts with a verb.

### 4.3 Full words

Do not shorten a name. The allowed short forms are the ones that everyone knows, such as `id`, `http`, `url`, `html`, `json`, `xml`, `sql` and `api`.

| ❌ | ✅ |
| --- | --- |
| `ctx`, `req`, `res` | `context`, `request`, `response` |
| `cfg`, `msg`, `val` | `config`, `message`, `value` |
| `db`, `conn` | `database`, `connection` |
| `args`, `err`, `idx` | `arguments`, `error`, `index` |
| `acc` | what it holds: `total`, `offenses` |

❌ **Counterexample:**

```gleam
import gleam/list

pub fn sum(os: List(Order)) -> Int {
  list.fold(os, 0, fn(acc, o) { acc + o.total })
}
```

✅ **Correct:**

```gleam
pub fn sum_order_totals(orders: List(Order)) -> Int {
  add_totals(orders, 0)
}

fn add_totals(orders: List(Order), total: Int) -> Int {
  case orders {
    [] -> total
    [first, ..rest] -> add_totals(rest, total + first.total)
  }
}
```

Single letters are for type parameters (`a`, `b`) and for mathematics.

### 4.4 Short, but complete

The context already says a lot. In a function about users, `user` is enough. `authenticated_user_object_from_database` is as hard to read as `u`.

### 4.5 A name says what the thing is

A value is a noun. A function is a verb with its object. Test each word of a name: what exactly does it refer to?

| ❌ | Why it is wrong | ✅ |
| --- | --- | --- |
| `transfer(a, b, 500)` | It does not say what moves | `move_money(from:, to:, cents:)` |
| `connection` inside `connection` | It hides the outer value | `transaction_connection` |
| `access_filter` | The value filters nothing. The store does | `access` |
| `data`, `info`, `utils` | They say nothing | The thing itself |

Do not use a name again for a different value in an inner scope.

### 4.6 One word, one meaning

A word means the same in every Dream package. `scope` is a group of routes under a guard. `context` is data for one request. `query` is SQL with its parameters. `row` reads columns into a type. Search the other packages before you pick a word.

Code that implements a protocol uses the words of the protocol, such as `simple_query` in the PostgreSQL driver.

### 4.7 Fix a wrong name everywhere

Rename in one change: public API, hidden modules, tests, docs, error messages. Then search the repo for the old word.

### 4.8 When no prefix fits

Pick a new verb, use it now, and propose it to Dream. Do not stop the work to wait for an answer.

**Why:** a forced prefix tells the reader something false. A private verb in each package gives the same job many names. A proposal to Dream keeps one list for every package.

1. **Make sure that nothing fits.** Say in one sentence what the function does. Compare that sentence with the "Job" column in 4.1.
2. **Look for the verb in use.** Search the other Dream packages and the open pull requests of Dream. If one of them already has a verb for this job, use that verb.
3. **Pick a verb.** It is a plain, exact word for the job. Its job is clearly different from the job of every listed prefix. Words such as `process_`, `do_` and `manage_` say nothing, so they are not allowed.
4. **Use it the same way everywhere.** Until Dream decides, every function in the package that does this job has this verb. The verb does no other job.
5. **Open a pull request to Dream** that adds the prefix to the naming page. Give its purpose, when to use it, examples, and when not to use it. For work in the Dream repo itself, add the entry in the pull request that first uses the prefix.
6. **Follow the outcome:**

| Outcome | When | What you do |
| --- | --- | --- |
| Adopted | The prefix has a new, clear job | Nothing. The names are already correct |
| Changed, then adopted | Dream wants a different word or a different limit | Rename to match, everywhere in one change (4.7) |
| Rejected | A listed prefix already does this job | Rename to that prefix, everywhere in one change (4.7) |

**Releasing before Dream decides.** An open proposal does not block a release.

- **Only private functions use the new prefix:** release. A later rename changes nothing for users.
- **A public function uses it:** wait for the answer if you can. If you cannot wait, release. If Dream then picks a different word, the rename is a breaking change, so it needs a major version (12.5).

**For the maintainers of Dream:** reject a new prefix only when a listed prefix already does the job, and name that prefix in the answer. If no listed prefix does the job, the gap is real. Adopt the proposal, or change it and then adopt it.

**Example.** `walk_` became a listed prefix this way. A function visited every file in a folder and in the folders below it. `get_` is for one part of a value, and `load_` reads what is stored. No listed prefix meant "visit each one".

❌ **Counterexample:** `get_` does not say that the function goes through the whole tree.

```gleam
pub fn get_folder(folder: Folder) -> List(String)
```

✅ **Correct:** use `walk_` for this job in the whole package, and propose it to Dream.

```gleam
pub fn walk_folder(folder: Folder) -> List(String)
```

The entry that the pull request adds:

```markdown
#### `walk_{noun}`
**Purpose:** Visits every part of a nested value or a folder, at every level.

**Use when:** The function must reach every level, such as the files in a folder and in its subfolders.

**Examples:** `walk_folder(folder)`, `walk_tree(tree)`

**Do NOT use when:** Getting one known part (use `get_{noun}` instead).
```

The outcome was "adopted", so no name had to change.

## 5. Imports and modules

### 5.1 Import names unqualified

Qualify a name only when two names clash.

**Why:** Dream code reads as a pipe of plain words. A prefix on each step is noise.

❌ **Counterexample:**

```gleam
import dream_test/matchers
import dream_test/unit

pub fn tests() {
  unit.describe("adding", [
    unit.it("adds two numbers", fn() {
      1 + 2
      |> matchers.should
      |> matchers.be_equal(3)
      |> matchers.or_fail_with("Expected 3")
    }),
  ])
}
```

✅ **Correct:**

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}

pub fn tests() {
  describe("adding", [
    it("adds two numbers", fn() {
      1 + 2
      |> should
      |> be_equal(3)
      |> or_fail_with("Expected 3")
    }),
  ])
}
```

On a clash, the subject of the file keeps the short name. The other one is qualified or gets an alias. Never add an alias with no clash.

```gleam
import dream_errors.{type Error}

pub type SearchError {
  NotFound(term: String)
}

/// `NotFound` is also a constructor of `dream_errors`, so that one is
/// qualified.
pub fn search_error_to_error(error: SearchError) -> Error(SearchError) {
  case error {
    NotFound(term:) -> dream_errors.NotFound("no result for " <> term, error)
  }
}
```

Import a type with `type`, as in `import gleam/option.{type Option}`. Without it, you import a constructor. Import only what you use.

### 5.2 One job for each module

A public function lives in the module that owns its data. Queries are in `query`, pools in `pool`, errors in `error`. A name clash between two features usually means that the split is wrong.

### 5.3 Split by responsibility, never by length

Split a module when it has a second job. The number of lines is not a reason. Too many small modules are also a fault, because a user must look up an import for each function. Make the work inside the library, and keep the outside simple.

A name is never both a public module and a public folder.

### 5.4 Hidden code goes under `internal/`

Gleam has only `pub`. By default, Gleam treats `src/<package>/internal/` as hidden, so `gleam.toml` needs no `internal_modules` line. In `internal/`, each module is in the folder of its job.

`@internal` is only for a function or a constant that must stay in the module of an opaque type: only that module can build or read the type, and another module of the package needs it. Hidden types, constants and other functions go under `internal/`. A module under `internal/` needs no `@internal`. No package calls the `@internal` code of another package.

❌ **Counterexample:** a user sees `array_codec` in the docs and imports it.

```text
src/dream_postgres/
  codec.gleam
  array_codec.gleam
```

✅ **Correct:**

```text
src/dream_postgres/
  codec.gleam               public
  pool.gleam                public
  internal/
    codec/array.gleam       hidden
    driver/catalog.gleam    hidden
```

### 5.5 Order in a file

1. The module doc (`////`)
2. Imports
3. Types
4. Public functions
5. Private functions

Do not use a reserved word such as `assert` or `type` in a path.

## 6. Errors

### 6.1 Never drop a reason

Handle the reason or pass it up. `Error(_)` and `Error(_error)` both lose it.

**Why:** the reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.

❌ **Counterexample:** every failure becomes "use port 3000".

```gleam
pub fn load_port(path: String) -> Int {
  case load_settings(path) {
    Ok(settings) -> settings.port
    Error(_) -> 3000
  }
}
```

✅ **Correct:** handle the one case that you expect, and pass up the rest.

```gleam
pub fn load_port(path: String) -> Result(Int, SettingsError) {
  case load_settings(path) {
    Ok(settings) -> Ok(settings.port)
    Error(FileMissing) -> Ok(3000)
    Error(reason) -> Error(reason)
  }
}
```

**A `case` directly on a call names the reason.** If the reason was handled before, put the `Result` in a name first. Then a reader sees that nothing is lost.

```gleam
pub fn load_port(path: String) -> Int {
  let logged = load_settings(path) |> log_failure
  case logged {
    Ok(settings) -> settings.port
    Error(_) -> 3000
  }
}
```

When there is no reason, write `Nil`. If the function gets a real reason later, this code stops compiling, and that is what you want.

```gleam
import gleam/dict.{type Dict, get}

pub fn get_count(counts: Dict(String, Int), name: String) -> Int {
  case get(counts, name) {
    Ok(count) -> count
    Error(Nil) -> 0
  }
}
```

### 6.2 Typed errors only

A public function returns `Result(value, SomeError)`. The error type has one constructor for each thing that can go wrong. Do not use `String` or `Nil` as a public error.

❌ **Counterexample:** a caller must compare text to find out what happened.

```gleam
pub fn charge_card(order: Order) -> Result(Receipt, String)
```

✅ **Correct:**

```gleam
pub type ChargeError {
  /// The bank refused the card. `code` is the code of the bank.
  CardDeclined(code: String)
  /// The card is past its last month.
  CardExpired
}

pub fn charge_card(order: Order) -> Result(Receipt, ChargeError)
```

A lookup that finds nothing is not an error. Give an `Option`.

### 6.3 Packages share one error type

Every Dream package that can fail maps its own error to `dream_errors.Error(cause)`. It keeps its own error whole as the `cause`. An app then matches on one type for every package.

```gleam
import dream_errors.{type Error, Conflict, NotFound, Unavailable}

/// The error of a store package.
pub type StoreError {
  KeyMissing(key: String)
  KeyTaken(key: String)
  StoreDown(reason: String)
}

/// Maps a store error to the shared error, with the store error as the cause.
pub fn store_error_to_error(error: StoreError) -> Error(StoreError) {
  case error {
    KeyMissing(key:) -> NotFound("no value for key " <> key, error)
    KeyTaken(key:) -> Conflict("the key " <> key <> " has a value", error)
    StoreDown(reason:) -> Unavailable("the store is down: " <> reason, error)
  }
}
```

| Constructor | Meaning |
| --- | --- |
| `NotFound` | The thing does not exist |
| `Retry` | Nothing happened, and the same call can succeed |
| `Conflict` | It clashes with existing state |
| `Invalid` | The input broke a rule |
| `Unavailable` | A service could not be reached |
| `Timeout` | A deadline passed |
| `Failed` | Anything else |

Do not use a catch-all that puts an unknown error in the wrong group.

**Every constructor carries the typed error as its `cause`.** `NotFound` has one from Dream Errors 2.0.0. A missing thing has details that code must be able to read (6.4).

### 6.4 An error becomes text only at a system boundary

An error stays a typed value for its whole life in the code. It becomes text only at a system boundary, where something must be printed or sent: the console, a log, an HTTP response.

**Why:** code can act on a type. It can retry a timeout and not a refused card, and the compiler checks that each case is handled. Text ends all of that. Only the boundary knows who reads the message and what that person can do.

❌ **Counterexample:** the error becomes text in the middle, so no caller can tell the two cases apart.

```gleam
import gleam/result.{map_error}

pub fn pay_order(order: Order) -> Result(Receipt, String) {
  charge_card(order) |> map_error(format_charge_error)
}
```

✅ **Correct:** the type travels up, and the console turns it into text.

```gleam
import gleam/io.{println, println_error}

pub fn pay_order(order: Order) -> Result(Receipt, ChargeError) {
  charge_card(order)
}

/// The console is a boundary, so the error becomes text here.
pub fn print_payment(order: Order) -> Nil {
  case pay_order(order) {
    Ok(_receipt) -> println("The order is paid.")
    Error(error) -> println_error(format_charge_error(error))
  }
}

fn format_charge_error(error: ChargeError) -> String {
  case error {
    CardDeclined(code:) ->
      "The bank refused the card (code " <> code <> "). Use a different card."
    CardExpired -> "The card is expired. Use a different card."
  }
}
```

**What the text says.** At the boundary, say what is wrong, where, and what to do, in plain words. Do not print a Gleam value.

- ❌ `UnexpectedToken(Let, Position(0))`
- ✅ `src/app.gleam:1:1: unexpected "let". Move it into a function.`

The `message` of a Dream error (6.3) does not replace the typed error. It is a note for developers and logs, next to the `cause`. It can name tables and hosts, so an app never shows it to its users.

## 7. The public API

A public name is a promise to every user.

### 7.1 Plan for what users need

Find the needs before you write code. Look at three sources: the protocol or standard, well-known libraries for the same job, and our own apps. Only the way that we build things stays hidden.

### 7.2 Each public type is complete

A user can build it and read each part of it. If it makes sense, they can turn it into text.

❌ **Counterexample:** users can make a `Color`, but they can never read it.

```gleam
pub opaque type Color {
  Color(red: Int, green: Int, blue: Int)
}

pub fn create_color(red red: Int, green green: Int, blue blue: Int) -> Color {
  Color(red:, green:, blue:)
}
```

✅ **Correct:** add a function for each thing that a user reads.

```gleam
pub opaque type Color {
  Color(red: Int, green: Int, blue: Int)
}

pub fn create_color(red red: Int, green green: Int, blue blue: Int) -> Color {
  Color(red:, green:, blue:)
}

pub fn get_red(color: Color) -> Int {
  color.red
}

pub fn get_green(color: Color) -> Int {
  color.green
}

pub fn get_blue(color: Color) -> Int {
  color.blue
}
```

### 7.3 Public constructors, or an opaque type

- Users build the value or match on it: make the constructors public.
- The value has a rule to protect, or it holds internals: make the type `opaque`.

An opaque type protects our internals. It never hides the user's own data from them.

### 7.4 A public signature names only public types

If a public function shows a type from `internal/`, the docs print `@internal` and a name that users cannot import. Declare a public type in its public module. An alias to a hidden type does not help, because Gleam prints the hidden type.

❌ **Counterexample:** what the docs page then shows

```text
pub fn named_connection(name: process.Name(@internal PoolMessage(config.Settings)))
```

CI builds the docs and fails when a page shows `@internal`.

### 7.5 Nothing is public without a use, and a test is not a use

Make something public only when a user needs it. A need that you planned for is a use. A test is not.

**Why:** you cannot take back a public name without breaking users. A public function for a test is also a shortcut around black-box testing. It tests the inside of the code, so the test breaks when the inside changes, and it does not show that a user gets the correct result.

❌ **Counterexample:** a step of the parser is public, so that a test can reach it.

```gleam
import gleam/string.{split_once}

/// Public only so that a test can call it.
pub fn split_header(line: String) -> Result(#(String, String), Nil) {
  split_once(line, on: ":")
}
```

✅ **Correct:** the step is private. The test calls `parse_headers` with a line such as `Host: localhost:3000`, and checks what comes back.

```gleam
import gleam/list.{filter_map}
import gleam/string.{split, split_once}

pub fn parse_headers(text: String) -> List(#(String, String)) {
  text
  |> split(on: "\n")
  |> filter_map(split_header)
}

fn split_header(line: String) -> Result(#(String, String), Nil) {
  split_once(line, on: ":")
}
```

If no public call can reach the code that you want to test, the code is dead. Delete it.

An `@internal` function that no other module of the package uses is public only for a test.

Two more things have no use: a public type or field that nothing sets, and a second way to do the same thing.

### 7.6 Public means documented and tested

Each public type, constructor, field, function and constant has a doc comment and a test.

## 8. API design

A user who knows one Dream package can guess how the next one works. Each rule here has a test that you can do on paper.

### 8.1 The subject comes first

**Test:** can you write `subject |> verb(..)` with no `_`?

❌ **Counterexample:**

```gleam
pub fn save_order(
  connection: Connection,
  order: Order,
) -> Result(Nil, ShopError) {
  todo
}

pub fn example(order: Order, connection: Connection) {
  order |> save_order(connection, _)
}
```

✅ **Correct:**

```gleam
pub fn save_order(
  order: Order,
  connection: Connection,
) -> Result(Nil, ShopError) {
  todo
}

pub fn example(order: Order, connection: Connection) {
  order |> save_order(connection)
}
```

For a table or a cache, the collection is the subject, as in `dict.get(dict, key)`.

### 8.2 Then what does the work, then labels

A connection, a client or a server is the last plain argument. Labels come after it. A person who acts is always `by:`.

**Test:** is the order the same in every function of the package?

❌ **Counterexample:** two orders, and two names for the same person.

```gleam
pub fn example(billing: Billing, id: Int, clerk: User) {
  load_invoice(billing, id, as_person: clerk)
  approve_invoice(id, billing, approver: clerk)
}

fn load_invoice(billing: Billing, id: Int, as_person person: User) -> Nil {
  todo
}

fn approve_invoice(id: Int, billing: Billing, approver person: User) -> Nil {
  todo
}
```

✅ **Correct:**

```gleam
pub fn example(billing: Billing, id: Int, clerk: User) {
  load_invoice(id, billing, by: clerk)
  approve_invoice(id, billing, by: clerk)
}

fn load_invoice(id: Int, billing: Billing, by person: User) -> Nil {
  todo
}

fn approve_invoice(id: Int, billing: Billing, by person: User) -> Nil {
  todo
}
```

### 8.3 Build with a pipe, end with one call

A fact that is always needed is an argument of the constructor. A fact that is optional or can repeat is a pipe step. One last function does the work.

**Test:** is an optional fact an argument?

❌ **Counterexample:** a new option breaks every caller.

```gleam
pub fn example() {
  send_mail("ada@example.com", "Hello", None, None, True)
}

pub fn send_mail(
  to: String,
  subject: String,
  copy_to: Option(String),
  reply_to: Option(String),
  tracked: Bool,
) -> Nil {
  todo
}
```

✅ **Correct:** a new option is a new function, so no caller changes.

```gleam
pub fn example() {
  mail(to: "ada@example.com", subject: "Hello")
  |> copy_to("team@example.com")
  |> send_mail
}
```

### 8.4 Say each fact once

**Test:** can two arguments of one call disagree?

❌ **Counterexample:** the person already has an organization, so this call can name a wrong one.

```gleam
pub fn example(report: Report, connection: Connection, admin: User) {
  report |> save_report(connection, organization: "acme", by: admin)
}

fn save_report(
  report: Report,
  connection: Connection,
  organization organization: String,
  by person: User,
) -> Nil {
  todo
}
```

✅ **Correct:**

```gleam
pub fn example(report: Report, connection: Connection, admin: User) {
  report |> save_report(connection, by: admin)
}

fn save_report(report: Report, connection: Connection, by person: User) -> Nil {
  todo
}
```

### 8.5 Join only values that live equally long

**Test:** does one value mix something for a request with something for the whole app?

A query and its parameters belong together. A person and a database connection do not. If you join them, the person disappears from the signature.

### 8.6 One shape for every case

**Test:** write all the cases one below the other. Do they read alike?

A feature that needs its own way to be called is usually a case of something that the package already has.

### 8.7 A mistake does not compile

**Test:** list what a user can get wrong. Does the compiler stop each one?

A required fact is an argument. If a pipe step sets a required fact, the unfinished value has its own type.

✅ **Correct:** nobody can add a reminder with no time.

```gleam
pub type ReminderDraft {
  ReminderDraft(name: String)
}

pub type Reminder {
  Reminder(name: String, hour: Int, minute: Int)
}

pub fn reminder(name name: String) -> ReminderDraft

pub fn daily_at(
  draft: ReminderDraft,
  hour hour: Int,
  minute minute: Int,
) -> Reminder

pub fn add_reminder(
  reminders: List(Reminder),
  reminder: Reminder,
) -> List(Reminder)
```

### 8.8 Pass values, not names in text

**Test:** can a typo in a string break it?

❌ **Counterexample:** `"order_piad"` compiles, and the receipt never goes out.

```gleam
pub fn example() {
  subscribe_by_name(to: "order_piad", handler: send_receipt)
}
```

✅ **Correct:** a wrong name does not compile. A handler for a different message does not compile either.

```gleam
pub fn example() {
  subscribe(to: order_paid(), handler: send_receipt)
}
```

### 8.9 Write the type before the name

**Test:** can you write the full type now, with every case?

Nobody can name a thing that has no definition yet. Write the cases first, and the name is usually clear.

### 8.10 A few outcomes are one type

**Test:** if a caller forgets one outcome, does the code compile?

❌ **Counterexample:** what does `None` mean here: no access, or full access?

```gleam
pub fn get_user_access(user: User) -> Option(String)
```

✅ **Correct:** the compiler makes the caller handle all three.

```gleam
pub type Access {
  /// The person can reach none of them.
  NoAccess(reason: String)
  /// Only the things that the person owns.
  OwnAccess(owner: String)
  /// Everything in the organization.
  FullAccess
}

pub fn get_user_access(user: User) -> Access
```

### 8.11 Time is UTC

**Test:** does a function take, store or convert a time zone?

All code uses UTC. Only the user interface turns it into local time.

### 8.12 The app owns its data

**Test:** does the package keep something that becomes old when the app's data changes?

When a package needs the app's data, the app supplies a named function that loads it.

### 8.13 Identity comes from the person

**Test:** can a caller name an organization or a role that is not their own?

Read the organization and the role from the person in `by:`. Never read them from a request body or a separate argument.

### 8.14 When you must break a rule

Say which rule in the pull request, and say why. The cost of building the better design is a fact to state, never the reason to choose a weaker one.

## 9. Tests

The purpose of a test is to make the code fail. Every rule in this section serves that purpose, and 9.7 says how to do it.

### 9.1 Test as a user

Tests call the public API, the way that a user does. They do not test private functions, and they do not call modules under `internal/`. A test does not use an `@internal` item, and does not call a hidden module or an Erlang file under `internal/` with `@external`. Line coverage of `src` is 100%, and the test run fails below that. Hidden code that no public call can reach is dead code. Delete it.

**Dream Errors has plain Gleam tests,** because it depends on no Dream package (12.6). What 9.2, 9.4 and 9.5 say about Dream Test does not count there. Its coverage is still 100%.

A unit test uses no network and gives the same result each time. An integration test can use a real server, and it cleans up after itself. For code that ends the program, such as a command that sets an exit code, use `dream_test/vm` from Dream Test 3.1.0. It runs the code in a separate BEAM and gives the exit code and the output.

### 9.2 Each test is written out

Each `it` is written in up to three parts, each under a comment line of its own, in this order:

- `// Arrange`, only when the test sets something up. A test with nothing to set up leaves it out.
- `// Act` runs the code that the test checks, one time, and gives its result a name with `let`.
- `// Assert` makes one assertion on that name and compares exact values.

Act and Assert are never in one pipe.

**Why:** the assertion checks one named value. A reader sees where the value came from and what is tested, without the two mixed together.

❌ **Counterexample:** Act and Assert in one pipe, so the value under test has no name.

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{it}
import gleam/string.{trim}

pub fn trims_a_name() {
  it("removes spaces around the name", fn() {
    // Arrange
    let name = "  Ada  "

    // Act
    // Assert
    trim(name)
    |> should
    |> be_equal("Ada")
    |> or_fail_with("Expected the name with no spaces around it")
  })
}
```

✅ **Correct:**

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{it}
import gleam/string.{trim}

pub fn trims_a_name() {
  it("removes spaces around the name", fn() {
    // Arrange
    let name = "  Ada  "

    // Act
    let cleaned = trim(name)

    // Assert
    cleaned
    |> should
    |> be_equal("Ada")
    |> or_fail_with("Expected the name with no spaces around it")
  })
}
```

❌ **Counterexample:** three checks in one test, with only a `Bool` to show when it fails.

```gleam
import dream_test/matchers.{be_true, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/string

pub fn tests() {
  describe("string.trim", [
    it("works", fn() {
      {
        string.trim(" a ") == "a"
        && string.trim("a") == "a"
        && string.trim("") == ""
      }
      |> should
      |> be_true
      |> or_fail_with("trim is broken")
    }),
  ])
}
```

✅ **Correct:**

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/string.{trim}

pub fn tests() {
  describe("cleaning up a name", [
    it("removes spaces around the name", fn() {
      // Arrange
      let name = "  Ada  "

      // Act
      let cleaned = trim(name)

      // Assert
      cleaned
      |> should
      |> be_equal("Ada")
      |> or_fail_with("Expected the name with no spaces around it")
    }),
    it("keeps the space between two names", fn() {
      // Arrange
      let name = " Ada Lovelace "

      // Act
      let cleaned = trim(name)

      // Assert
      cleaned
      |> should
      |> be_equal("Ada Lovelace")
      |> or_fail_with("Expected the inner space to stay")
    }),
  ])
}
```

Do not make tests from a list with `map`, `zip` or `fold`. A reader must see each case. One use of a list is allowed: the same written-out tests against a list of servers, such as PostgreSQL 16 to 19.

### 9.3 A test name states the behavior, not how it is tested

This is the black-box rule (9.1) for names. The name says which behavior the test protects. It does not say how the code does it, or how the test checks it.

**Why:** the name is then independent of the implementation. You can rewrite the code, or test the same behavior in a different way, and the name is still true. A name changes only when the behavior changes.

**Check:** imagine that you rename the function, change the error type and test the behavior through a different call. If the name must change, it describes the implementation.

❌ **Counterexample:** the name repeats the call, the input and the result.

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/string.{trim}

pub fn tests() {
  describe("trim", [
    it("trim returns Ada for two spaces on each side", fn() {
      // Arrange
      let name = "  Ada  "

      // Act
      let cleaned = trim(name)

      // Assert
      cleaned
      |> should
      |> be_equal("Ada")
      |> or_fail_with("Expected the name with no spaces around it")
    }),
  ])
}
```

✅ **Correct:** the test is the same, and the name states the behavior.

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/string.{trim}

pub fn tests() {
  describe("cleaning up a name", [
    it("ignores spaces around the name", fn() {
      // Arrange
      let name = "  Ada  "

      // Act
      let cleaned = trim(name)

      // Assert
      cleaned
      |> should
      |> be_equal("Ada")
      |> or_fail_with("Expected the name with no spaces around it")
    }),
  ])
}
```

Now test the same behavior in a different way: use three spaces, or clean the name through a sign-up form. The first name is wrong after each change. The second name is still true.

Leave these out of a name: function names, constructors, error values, internal steps, bit patterns. The same rule applies to the names of `describe` and `group`.

| ❌ Describes the implementation | ✅ States the behavior |
| --- | --- |
| `v4_from gives SizeError(128, 120)` | refuses bytes that are too short to be a UUID |
| `from_string` (a group) | reading a UUID from text |
| `get_user returns Error(NotFound)` | reports a user that does not exist |
| `calls the cache before the database` | does not load the same user two times |

Be exact. A name such as `works` or `returns an error` does not say which behavior it protects.

The name must also be true. A test named "prints the path and a summary" that checks only the exit code gives false confidence.

### 9.4 Every assertion is a matcher

Do not compute a `Bool` or a count and then compare it. Look at the matchers of Dream Test first: `be_equal`, `be_ok`, `be_error`, `be_some`, `have_length`, `contain`, `contain_string`, `be_in_range` and more. Then look in `test/matchers/`.

❌ **Counterexample:** on failure it says "expected True, got False".

```gleam
import dream_test/matchers.{be_true, or_fail_with, should}
import dream_test/unit.{describe, it}
import gleam/list

pub fn tests() {
  describe("tags of an order", [
    it("includes the gift tag", fn() {
      list.contains(["new", "gift"], "gift")
      |> should
      |> be_true
      |> or_fail_with("Expected the gift tag")
    }),
  ])
}
```

✅ **Correct:** on failure it shows the list.

```gleam
import dream_test/matchers.{contain, or_fail_with, should}
import dream_test/unit.{describe, it}

pub fn tests() {
  describe("tags of an order", [
    it("includes the gift tag", fn() {
      ["new", "gift"]
      |> should
      |> contain("gift")
      |> or_fail_with("Expected the gift tag")
    }),
  ])
}
```

### 9.5 A custom matcher has its own file

Put it in `test/matchers/`, one for each file, made so that other tests can use it. It takes a `MatchResult(a)` and returns a `MatchResult(b)`. It has no nested `case`. On failure it shows the value.

```gleam
// test/matchers/extract_first.gleam
import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import gleam/option.{Some}

/// The first item of a list. Fails for an empty list.
pub fn extract_first(result: MatchResult(List(item))) -> MatchResult(item) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk([first, ..]) -> MatchOk(first)
    MatchOk([]) -> fail_empty_list()
  }
}

fn fail_empty_list() -> MatchResult(item) {
  MatchFailed(AssertionFailure(
    operator: "extract_first",
    message: "Expected a list with an item",
    payload: Some(CustomMatcherFailure(
      actual: "[]",
      description: "The list is empty",
    )),
  ))
}
```

### 9.6 Where test code goes

```text
test/
  <package>_test.gleam     the test main, with the coverage limit
  <package>/…_test.gleam   one file for each source module
  matchers/                one custom matcher in each file
  fixtures/                inputs and builders that tests share
  snippets/                the code blocks of the docs
```

Do not write a helper function for one test in a test file. If you want one, you usually need a matcher or a fixture.

### 9.7 Try to make the code fail

No number of tests proves that code works. A test can only show that it fails. So be as hostile to your own code as you can. Assume that it has bugs, and write as many tests as you can think of to make it break.

**Why:** a person who wants to show that code works picks input that works. The bugs are in the input that nobody tried. This is the main idea of *The Art of Software Testing* by Glenford Myers (1979): to test is to look for errors, and a test that finds one is a success.

Before you write the tests, ask how this code can fail. Try each attack that applies:

| Attack | Examples |
| --- | --- |
| Nothing | an empty text, an empty list, zero, a missing field |
| The edges | the smallest and the largest allowed value, then one step past each |
| The wrong thing | letters for a number, broken JSON, bytes that are not UTF-8 |
| Too much | a very long text, a deep tree, a million rows |
| The wrong order | close before open, the same call two times, two calls at the same time |
| A broken world | the database is down, the answer is late, the answer stops halfway |
| A hostile user | SQL in a name, `../` in a path, the id of another user |

❌ **Counterexample:** one friendly test. It runs every line of this function, so coverage is 100%. The function accepts port 70000.

```gleam
import gleam/int.{parse}
import gleam/result.{replace_error}

pub type PortError {
  PortNotANumber(text: String)
}

pub fn parse_port(text: String) -> Result(Int, PortError) {
  parse(text) |> replace_error(PortNotANumber(text:))
}
```

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import shop/port.{parse_port}

pub fn tests() {
  describe("reading a port from the settings", [
    it("accepts a usual port", fn() {
      // Arrange
      let text = "3000"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Ok(3000))
      |> or_fail_with("Expected port 3000")
    }),
  ])
}
```

✅ **Correct:** the tests attack the function. They make you write the missing check.

```gleam
import gleam/int.{parse}

pub type PortError {
  PortNotANumber(text: String)
  PortOutOfRange(port: Int)
}

pub fn parse_port(text: String) -> Result(Int, PortError) {
  case parse(text) {
    Ok(port) if port >= 1 && port <= 65_535 -> Ok(port)
    Ok(port) -> Error(PortOutOfRange(port:))
    Error(Nil) -> Error(PortNotANumber(text:))
  }
}
```

```gleam
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import shop/port.{PortNotANumber, PortOutOfRange, parse_port}

pub fn tests() {
  describe("reading a port from the settings", [
    it("accepts a usual port", fn() {
      // Arrange
      let text = "3000"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Ok(3000))
      |> or_fail_with("Expected port 3000")
    }),
    it("accepts the highest port that exists", fn() {
      // Arrange
      let text = "65535"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Ok(65_535))
      |> or_fail_with("Expected the highest port")
    }),
    it("refuses a port one above the highest", fn() {
      // Arrange
      let text = "65536"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Error(PortOutOfRange(65_536)))
      |> or_fail_with("Expected a refusal above the highest port")
    }),
    it("refuses port zero", fn() {
      // Arrange
      let text = "0"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Error(PortOutOfRange(0)))
      |> or_fail_with("Expected a refusal of port zero")
    }),
    it("refuses a port below zero", fn() {
      // Arrange
      let text = "-1"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Error(PortOutOfRange(-1)))
      |> or_fail_with("Expected a refusal below zero")
    }),
    it("refuses an empty setting", fn() {
      // Arrange
      let text = ""

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Error(PortNotANumber("")))
      |> or_fail_with("Expected a refusal of an empty setting")
    }),
    it("refuses a number with text after it", fn() {
      // Arrange
      let text = "3000; rm"

      // Act
      let port = parse_port(text)

      // Assert
      port
      |> should
      |> be_equal(Error(PortNotANumber("3000; rm")))
      |> or_fail_with("Expected a refusal of extra text")
    }),
  ])
}
```

**A bug that you find is a success.** Keep its test. Run that test on the old code and see it fail, then fix the code and see it pass. Then attack the code near the bug, and look for the same mistake in other places.

**A test that cannot fail attacks nothing.** Break the code on purpose, and make sure that a test notices.

**Full coverage is the start, not the goal.** Coverage shows that a line ran. It does not show that anybody tried to break it.

## 10. Documentation

Docs are part of the change. A change is not done while a doc that it touches is wrong.

### 10.1 Document every public item

A public function has a one-sentence summary that starts with a verb. Then say what it returns, with its errors. Then give an example with its imports. Document each constructor and each field of a public type. Each module starts with a `////` doc.

❌ **Counterexample:** it repeats the name, it jokes, and it does not say what happens when nothing matches.

```gleam
/// Finds a cookie! Pretty neat, huh?
pub fn get_cookie(cookies: List(Cookie), name: String) -> Option(Cookie)
```

✅ **Correct:**

````gleam
/// Gets the first cookie with this name.
///
/// Returns `None` when no cookie has the name. The search ignores case.
///
/// ### Read the session cookie
///
/// ```gleam
/// import dream/http/cookie.{get_cookie, simple_cookie}
///
/// pub fn session() {
///   [simple_cookie("session", "abc")]
///   |> get_cookie("session")
/// }
/// ```
pub fn get_cookie(cookies: List(Cookie), name: String) -> Option(Cookie)
````

In a real package, the heading of the example also has the "Tested snippet" badge (10.3).

### 10.2 Every README has the same shape

These sections, in this order, with no others:

1. Logo, tagline and badges
2. `## What is {Name}?`
3. `## Features`
4. `## A Quick Example`
5. `## Installation`
6. `## Guides`
7. `## Requirements`
8. `## About Dream`
9. `## Contributing`
10. `## License`

A topic that only one package has becomes a group in Features plus a guide.

**Names.** In prose, write "Dream Postgres". Write `dream_postgres` only for code and commands. Name the package once in a paragraph, then write "it".

**Tagline.** One short plain line. The same line is the `description` in `gleam.toml`.

- ❌ "UUIDs for Gleam: all of RFC 9562, and each 128-bit value is valid"
- ✅ "Your SQL, as typed Gleam functions."

**What is {Name}?** Start with the problem that the reader has. Then say what the product does for them and why they can trust it. Use no type names, commands, file names or standard numbers here.

❌ **Counterexample:**

```markdown
dream_postgres is a PostgreSQL client for Gleam on the Erlang target. It keeps a pool of connections, checks the codecs of each query against the types of the database before the query runs, and runs transactions as a pipe of steps.
```

✅ **Correct:**

```markdown
Dream Postgres connects your Gleam app to PostgreSQL and keeps it honest. Write the SQL you already know and get typed results back. When a change to your schema breaks a query, your app tells you the moment it starts, not when a customer finds it.
```

**Features.** Group them under `###` headings. Each group has one line with a link to its guide, then a table with the columns "Feature" and "What you get". Each row is true of the code today.

**About Dream.** Use this text, with the name of the package in the last paragraph:

```markdown
[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely and is fully tested. All of them share one naming style. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

Dream Postgres works on its own. You don't need the rest of Dream to use it.
```

### 10.3 Every code block is tested

A block with no tested source can be wrong, and nobody knows until a reader tries it.

1. Put the code in `test/snippets/<name>.gleam`.
2. Run it from a test.
3. Copy it into the doc, as the full file or as a range of lines.
4. Put a heading directly above the block, with the "Tested snippet" badge. The badge links to the file at the release tag.
5. Run `gleam run -m dream_snippets`. It compares each block with its file.

❌ **Counterexample:** no heading, no badge, and a relative link that does not work on HexDocs.

````markdown
See [the code](../test/snippets/read_folder.gleam):

```gleam
read_folder("migrations")
```
````

✅ **Correct:**

````markdown
### Read a folder <a href="https://github.com/TrustBound/dream_migrate/blob/1.0.0/test/snippets/read_folder.gleam#L4-L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
…lines 4 to 9 of the file…
```
````

An example of bad code is real code too. It compiles, and the text next to it says why it is bad. In an upgrade guide, show the old and new code as a `diff` block from the real Git history.

Other kinds of block are also copies of something real:

| Block | Copied from |
| --- | --- |
| Commands (`bash`, `sh`) | A script that CI or a test runs |
| Output (`text`) | A file that a test compares with the real output |
| Any other file (`toml`, `yaml`, `sql`) | A file that the tests or CI use |
| Something that nothing can run, such as a diagram | Nothing. Write `illustration` after the language, as in `text illustration`. Keep these few |

Every fence names its language.

### 10.4 Guides solve a problem

A guide is not a list of functions. HexDocs has that. A guide takes the reader through one real problem from start to finish. It has a table of contents at the top, working code early, numbered steps, common pitfalls, and where to go next. Guides are in `docs/guides/`, with plain names and no numbers.

### 10.5 Tone

| Document | Tone |
| --- | --- |
| README | Confident, plain and specific |
| Quick start | Direct. Code first |
| Tutorial | A patient teacher |
| Guide | Practical, ready to copy |
| API reference | Exact, with no personality |
| Comparison | Fair. Say what Dream is not good at |

- Be specific. "Faster" and "better" mean nothing without a number.
- Be true. Check each claim.
- Use normal human English, as you say it aloud.
- Use one "and" in a sentence.
- Say what the product does, not what it avoids.
- Link with words that describe the target, never "click here".

**Never speak badly of another project, tool or person.** This includes jokes about them. State the fact and the reason. Coding humor has one place, the note in a commit message (12.1).

- ❌ "The old client's API is a mess, so we wrote our own."
- ✅ "We replace the old client so that we can return the full error code of PostgreSQL."

## 11. Processes and Erlang code

Ask how an experienced Erlang engineer solves the problem. Take the first answer that fits:

1. **No state?** Write a pure function.
2. **State?** Use an actor.
3. **Must it survive a crash?** Put the actor under a supervisor, and load its state when it starts.
4. **Do many processes read it at the same time?** Use an ETS table that a supervised process owns.
5. **Must you know when a process ends?** Use a monitor. Use a link when both must end together.
6. **Does it run on a schedule?** Use a timer message. Do not poll in a loop.

Do not:

- start a process that does real work with no supervisor
- keep state in a closure or a global
- catch a crash to hide it
- send all reads through one process when ETS can serve them
- add Redis or a queue for something that the BEAM already does

**Erlang code.** Use it only when Gleam has no way to do the job. Keep it thin, and put the logic and the types in Gleam. Never give a raw Erlang term to a user. In Erlang code, use `fun name/arity` or a list comprehension, not `fun(X) -> ... end`.

## 12. Commits, CI and releases

### 12.1 A commit message says why

The diff already shows what changed. The message is the only place where the reason stays.

❌ **Counterexample:**

```text
fix: update config.gleam
```

✅ **Correct:**

```text
fix(DRM-123): keep the folder's excludes when a rule sets only severity

## Why This Change Was Made
- A user who set one severity got offenses in files that they had excluded.

## What Was Changed
- setting_exclude uses the folder's list when the rule has none of its own.

## Note to Future Engineer
- An empty list on a rule means "not set". It does not mean "exclude nothing". If you lost an afternoon to that, welcome. We kept you a chair.
```

**The message has these three sections, in this order.** Below the title comes one empty line, then `## Why This Change Was Made`, `## What Was Changed` and `## Note to Future Engineer`. Each section has at least one line of text. No text comes before the first section.

**Humor belongs in the note to the future engineer.** It can be sarcastic about the code, the bug or the situation. It is never about a person, a project or a tool (10.5). The useful fact comes first, and the joke comes after it.

**Why:** a person who reads that note probably just went through some pain with this code. The joke gives them a moment of relief, and tells them "we get you, we were here too". So laugh with the reader, never at them.

- ❌ "The old library gets this wrong, because of course it does."
- ❌ "If you read the docs, you already know this."
- ✅ "This took two days to find and one character to fix. If you are here at 2 a.m., we were too."

**The title names the main subject of the commit.** In a long list of titles, a reader can tell this commit from each other one and can find it again. The title follows Conventional Commits: `type(scope): subject`.

The types are `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `ci` and `chore`. Add `!` for a breaking change. The scope is the issue number, or the part of the project when there is no issue.

### 12.2 What CI checks

`make check` runs the same steps on your machine:

1. `gleam format --check src test`
2. `gleam build --warnings-as-errors`
3. `gleam test`, which fails below 100% coverage
4. `gleam docs build`
5. The check for `@internal` in the docs pages
6. `gleam run -m dream_snippets`

Never call a change ready while CI is red.

### 12.3 Branches and pull requests

`main` is the only long-lived branch. Work on `feature/…` or `fix/…`, and open a pull request. Put related issues in one pull request, with one commit for each. Give each pull request the correct labels.

### 12.4 The files that every package has

- `README.md`, `LICENSE`, `CHANGELOG.md`
- `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`
- `docs/guides/`
- `releases/release-<version>.md`
- `Makefile` with `make check`
- CI and publish workflows
- `.gitignore`

**A file that holds a secret is never in Git.** Files with environment settings (`.env` and `.env.*`), private keys and certificates (`*.pem`, `*.key`, `*.p12`) are in `.gitignore`, and no commit has one. An example file with no real value in it, such as `.env.example`, is allowed. So is a key or certificate that only a test uses and that protects nothing: it lives under `test/`.

### 12.5 Releases

- Follow Semantic Versioning. Removing or renaming something public is a major change. So is a change in behavior that users depend on.
- The tag is the bare version: `3.0.0`, not `v3.0.0`. A pushed tag starts the publish.
- The tag, `gleam.toml`, the changelog and the release notes name the same version.
- A published package depends only on Hex packages. It has no path or Git dependency, also not for development.
- Before you publish, build each package that uses this one against the new version. You cannot take back a published version.

Release notes have these sections: Key Highlights, What's New, Removed, Bug Fixes, Known Limits, Testing, Upgrading, Documentation, Community. Leave out Removed, Bug Fixes or Known Limits when there is nothing to say. Testing gives real numbers and names the machine.

### 12.6 Dependencies point down

**What a package ships with is at a lower level.** This is the list under `[dependencies]` in `gleam.toml`. If two packages need each other there, the levels are wrong. Fix that first.

| Level | Packages | What they ship with |
| ---: | --- | --- |
| 4 | Dream Agent HTTP | Dream, Dream Agent, Dream Access, Dream UUID |
| 4 | Dream Agent Voice | Dream Agent, Dream Access, Dream UUID |
| 3 | Dream, Dream Mock Server | Dream HTTP Server |
| 3 | Dream Model, Dream Migrate | Dream Postgres |
| 3 | Dream Agent | Dream Access, Dream UUID |
| 2 | Dream Access | Dream UUID |
| 2 | Dream HTTP Server | Dream Socket Server |
| 2 | Dream OpenSearch | Dream HTTP Client |
| 2 | Dream Postgres | Dream UUID |
| 2 | Dream Standards: the rules of this document | Dream Quality |
| 2 | Dream Quality Matchers | Dream Quality, Dream Test |
| 1 | Dream Quality: the tool that runs the rules | Only Dream Errors |
| 1 | Dream Test, Dream Snippets, Dream HTTP Client, Dream Socket Server, Dream ETS, Dream JSON, Dream UUID, Dream Config | Only Dream Errors |
| 0 | Dream Errors | No Dream package |

Every package also ships with Dream Errors (6.3). A new package gets its place in this table before its first release. Dream Standards holds the same list, so change both together.

**What a package uses only for its own tests and checks has no level.** This is the list under `[dev-dependencies]`. It never reaches a user, and Gleam does not read it in a dependency. So Dream Snippets can test itself with Dream Test, and there is no circle.

Every package uses Dream Test, Dream Snippets, Dream Quality and Dream Standards in this way. Five packages are different:

| Package | Its own tests use | What checks it from a small project of its own, in the same repository |
| --- | --- | --- |
| Dream Errors | Plain Gleam | Dream Quality, Dream Standards, Dream Snippets |
| Dream Test | Its own code | Dream Quality, Dream Standards, Dream Snippets |
| Dream Snippets | Dream Test | Dream Quality, Dream Standards |
| Dream Quality | Dream Test, Dream Snippets | Dream Standards |
| Dream Quality Matchers | Dream Test, Dream Snippets | Dream Standards |

Without the project of its own, Dream Errors, Dream Test and the tools wait for each other at each new major version of Dream Errors. Then nobody can release first.

## 13. Apps built on Dream

Dream does not force a structure. This is the one that we use.

| Folder | Job | It does not |
| --- | --- | --- |
| `controllers/` | HTTP: read the request, choose the response | hold SQL or business rules |
| `models/` | Read and write data, give domain types | know about HTTP |
| `operations/` | Business rules that use more than one model | make JSON or HTML |
| `views/` | Turn domain types into JSON, HTML or CSV | load data |
| `middleware/` | Work before or after a controller | hide itself. Each route lists its own |
| `services/` | Start shared things one time | change for each request |

- **Services** holds what the whole app shares, such as the database and HTTP clients. Keep it small.
- **Context** holds data for one request, such as the user and the request id.
- Only a controller or middleware receives `Services`. It passes the specific value on.

❌ **Counterexample:** the model can reach everything, and it decides the HTTP response.

```gleam
pub fn load_user(services: Services, id: Int) -> Response {
  case query_user(id, services.database) {
    Ok(user) -> json_response(200, user.name)
    Error(UserMissing) -> json_response(404, "not found")
  }
}
```

✅ **Correct:**

```gleam
// models/user_model.gleam
pub fn load_user(id: Int, database: Connection) -> Result(User, UserError) {
  query_user(id, database)
}

// controllers/user_controller.gleam
pub fn show_user(
  request: Request,
  _context: Context,
  services: Services,
) -> Response {
  case load_user(request.id, services.database) {
    Ok(user) -> json_response(200, user.name)
    Error(UserMissing) -> json_response(404, "not found")
  }
}
```

## 14. Review checklist

**Code**

- [ ] No nested `case`, no closure or `fn` in `src` outside the three exceptions, and each capture is passed straight on
- [ ] Errors stay typed, and become text only at a boundary
- [ ] No `Error(_)`, `panic`, `let assert`, `assert`, `todo` or `echo` in `src`
- [ ] Names are full words, and each function starts with the correct verb
- [ ] The noun of a function is plural when it gives more than one item
- [ ] A function named as the value that it gives only makes the value
- [ ] Each new prefix has a pull request to Dream
- [ ] Imports are unqualified where nothing clashes
- [ ] Zero warnings, and formatted

**API**

- [ ] The subject is first, then what does the work, then labels
- [ ] Optional facts are pipe steps
- [ ] No two arguments of one call can disagree
- [ ] The compiler stops each mistake that it can
- [ ] No hidden type shows in the docs
- [ ] Each public name has a user who needs it, and none is public for a test

**Tests**

- [ ] Each case is its own `it`, with Arrange when it sets something up, then Act and Assert, never in one pipe
- [ ] Each name states the behavior, and it stays true if the code or the test is rewritten
- [ ] Each assertion is a matcher
- [ ] The tests attack the code: nothing, the edges, the wrong thing, too much, the wrong order, a broken world, a hostile user
- [ ] For a bug fix, the test fails on the old code
- [ ] Coverage is 100%

**Docs**

- [ ] Each public item has a doc comment, with an example for each function
- [ ] Each code block has a tested file and a badge
- [ ] The README has the standard shape
- [ ] The changelog has an entry
- [ ] Nothing speaks badly of another project

## 15. Sources

| Part | Source |
| --- | --- |
| 2 | Dream: `docs/reference/design-principles.md` |
| 3 | Dream Test: `STANDARDS.md`. Dream: `.cursor/commands/standards.md` |
| 4 | Dream: `docs/reference/naming-conventions.md` |
| 5 | Dream Test: `STANDARDS.md`. Dream: `docs/reference/public-api.md` |
| 6 | Dream: `docs/contributing/testing.md`. Dream Errors: `src/dream_errors.gleam` |
| 7 | Dream: `docs/reference/public-api.md` |
| 8 | Dream: `docs/reference/api-design.md` |
| 9 | Dream Migrate, Dream Errors, Dream UUID and Dream Test: `CONTRIBUTING.md`. Dream: `docs/contributing/testing.md`, with the Dream 3 version from pull request 89 |
| 10 | Dream: `docs/contributing/tone-guide.md` and `contributing.md` on `release/3.0.0`, with the block rules from pull request 89 |
| 11 | Dream: `.cursor/commands/gleam.md` on `release/3.0.0` |
| 12 | Dream Test and Dream Migrate: `CONTRIBUTING.md`, the `Makefile` and the workflows |
| 13 | Dream: `.cursor/commands/patterns.md` |

**Rules that are not on a page in a Dream repo yet:**

- **Decided by the owner of the standards, or in the house coding standard:** 2.4, the capture rule in 3.2, 3.3, 3.7, 4.7, 4.8, 5.3, 5.5, 6.2, 6.4, 7.5, 9.7, 12.6, the humor rule in 12.1, the rule about jokes in 10.5, and the README text in 10.2 where it differs from the tone guide.
- **Book:** *The Art of Software Testing*, Glenford J. Myers, 1979, for rule 9.7.
