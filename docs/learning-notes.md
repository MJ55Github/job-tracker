# Learning notes

My notes on what I built and what the code means. Newest first.

## 2026-12-28: My first Express server (TRACK-3)

### What I did
1. Created the branch `TRACK-3-crud-routes`.
2. Ran `npm init -y`, which made `package.json`, the list of what the project needs.
3. Ran `npm install express`, which downloaded Express into `node_modules`.
4. Wrote `src/server.js`, based on the Hello World example in the [Express docs](https://expressjs.com).
5. Ran `node server.js` and saw "Hello, World!" at http://localhost:3000.

### The code, line by line

```js
// Bring in Express, the library I installed with npm.
import express from 'express'

// Run Express to create my server, and name it "app".
// Nothing is running yet. This only creates it.
const app = express();

// The port number my server will use.
const port = 3000;

// When someone visits the home page ('/'), run this function.
// req = the request coming in, res = the response I send back.
app.get('/', (req, res) => {
    // Send this text to the browser.
    res.send("Hello, World!");
});

// Start the server and wait for requests on port 3000.
// The function inside runs once, when the server has started.
app.listen(port, () => {
    // This prints in my terminal, not in the browser.
    console.log(`Example app listening on port ${port}`);
});
```

### The confusing parts

**`const app = express();`**
`express` is a function I imported. The `()` runs it, and it gives me back a new server. I save that in `app` so I can use it on the lines below. The name `app` is only a habit, and any name would work.

**`app.get('/', ...)`**
This sets up a rule. It doesn't run the function right away. It has three parts:

| Part | Meaning |
|---|---|
| `get` | The kind of request. GET means "read something" |
| `'/'` | The address. `/` is the home page |
| `(req, res) => { ... }` | The function to run when a request matches |

It means: "**When** someone asks for `/`, **do** this."

**`app.listen(port, ...)`**
This turns the server on. Without it, the program would set up the rule and then exit. It's also why the terminal looks stuck: the server is waiting for requests. Ctrl+C stops it.

**`(req, res) => { ... }`**
A function without a name. I give it to Express, and Express runs it later, each time a request comes in.

**`` `...${port}` ``**
Text in backticks can have a variable inside it. `${port}` becomes `3000`.

### What happens when I open the page
1. The browser sends a GET request for `/` to port 3000.
2. Express finds the matching rule, `app.get('/')`.
3. It runs my function.
4. `res.send` sends the text back.
5. The browser shows "Hello, World!"

### The error I hit
`SyntaxError: Identifier 'express' has already been declared`

I had brought in Express twice, with both `import` and `require`. They are two styles for the same job:
- `import` is ES Modules (ESM), the newer standard. This project uses it.
- `require` is CommonJS, the older Node style. Many examples online still use it.

I fixed it by deleting the `require` line.

**What I learned about errors:** look for the file and line number (`server.js:2`) and the line with `SyntaxError`. I can skip the lines that start with `at` when they only point to Node's own code.

### How this connects to the job tracker
My real routes will have the same shape as `app.get('/')`:

| Route | What it will do | SQL I already used |
|---|---|---|
| `app.get('/applications', ...)` | List my jobs | `select` |
| `app.post('/applications', ...)` | Add a job | `insert` |
| `app.patch('/applications/:id', ...)` | Change a job | `update` |
| `app.delete('/applications/:id', ...)` | Remove a job | `delete` |

### In my own words
<!-- Without looking above: what do these three lines do? -->
- `const app = express();`
- `app.get('/', ...)`
- `app.listen(port, ...)`
