const express = require("express");
const oracledb = require("oracledb");
const cors = require("cors");

// Use Thin mode for easiest setup (no Oracle Client required)
oracledb.initOracleClient();
oracledb.fetchAsString = [oracledb.CLOB];

const app = express();
app.use(cors());
app.use(express.json());

// Oracle connection configuration
const dbConfig = {
  user: "system",         // Change to your Oracle username
  password: "sharilyn",   // Change to your Oracle password
  connectString: "localhost:1521/xe" // Change to your DB string (usually localhost:1521/xe or ORCL)
};

// Helper function to lowercase result keys for frontend compatibility
function lowercaseKeys(rows) {
  if (!rows) return [];
  return rows.map(row => {
    const newRow = {};
    for (const key in row) {
      newRow[key.toLowerCase()] = row[key];
    }
    return newRow;
  });
}

// Helper function to execute queries
async function runQuery(sql, params = [], options = {}) {
  let connection;
  try {
    connection = await oracledb.getConnection(dbConfig);
    // For SELECT queries, return as objects
    if (sql.trim().toUpperCase().startsWith("SELECT")) {
      options.outFormat = oracledb.OUT_FORMAT_OBJECT;
    } else {
      options.autoCommit = true; // Auto-commit for INSERT/UPDATE/DELETE
    }
    const result = await connection.execute(sql, params, options);

    // Convert keys to lowercase for frontend compatibility
    if (result.rows) {
      result.rows = lowercaseKeys(result.rows);
    }

    return result;
  } catch (err) {
    console.error("Database Error:", err);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error("Error closing connection:", err);
      }
    }
  }
}

// Test route
app.get("/", (req, res) => {
  res.send("Oracle Backend is working");
});

// Get all users
app.get("/users", async (req, res) => {
  try {
    const result = await runQuery('SELECT * FROM shop_users');
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Register user
app.post("/register", async (req, res) => {
  const { full_name, email_id, password, phone_no } = req.body;
  const sql = 'INSERT INTO shop_users (full_name, email_id, password, phone_no) VALUES (:1, :2, :3, :4)';
  try {
    await runQuery(sql, [full_name, email_id, password, phone_no]);
    res.send("User registered successfully");
  } catch (err) {
    res.status(500).send("Error registering user");
  }
});

// Login user
app.post("/login", async (req, res) => {
  const { email_id, password } = req.body;
  const sql = 'SELECT * FROM shop_users WHERE email_id = :1 AND password = :2';
  try {
    const result = await runQuery(sql, [email_id, password]);
    if (result.rows.length > 0) {
      res.json({ status: "success", user: result.rows[0] });
    } else {
      res.json({ status: "fail" });
    }
  } catch (err) {
    res.status(500).send("Error logging in");
  }
});

// Get all products
app.get("/products", async (req, res) => {
  try {
    const result = await runQuery("SELECT * FROM products");
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Add to cart
app.post("/add-to-cart", async (req, res) => {
  const { user_id, product_id, quantity } = req.body;
  try {
    // Check if cart exists
    const cartRes = await runQuery("SELECT cart_id FROM cart WHERE user_id = :1", [user_id]);
    let cart_id;

    if (cartRes.rows.length > 0) {
      cart_id = cartRes.rows[0].cart_id;
    } else {
      // Create new cart and return the ID directly using Oracle's RETURNING clause
      // Note: Since runQuery is a helper, we'll do an insert and then a fetch for simplicity
      // but ensure autoCommit is true.
      await runQuery("INSERT INTO cart (user_id) VALUES (:1)", [user_id]);
      const newCart = await runQuery("SELECT cart_id FROM cart WHERE user_id = :1", [user_id]);
      cart_id = newCart.rows[0].cart_id;
    }

    // Check if product in cart_items (PLURAL)
    const itemRes = await runQuery("SELECT * FROM cart_items WHERE cart_id = :1 AND product_id = :2", [cart_id, product_id]);

    if (itemRes.rows.length > 0) {
      await runQuery("UPDATE cart_items SET quantity = quantity + :1 WHERE cart_id = :2 AND product_id = :3", [quantity, cart_id, product_id]);
      res.send("Quantity updated");
    } else {
      await runQuery("INSERT INTO cart_items (cart_id, product_id, quantity) VALUES (:1, :2, :3)", [cart_id, product_id, quantity]);
      res.send("Added to cart");
    }
  } catch (err) {
    console.error(err);
    res.status(500).send(err.message);
  }
});

// View cart items
app.get("/cart/:user_id", async (req, res) => {
  const user_id = req.params.user_id;
  const sql = `
    SELECT p.product_id, p.p_name, p.price, ci.quantity
    FROM cart c
    JOIN cart_items ci ON c.cart_id = ci.cart_id
    JOIN products p ON ci.product_id = p.product_id
    WHERE c.user_id = :1
  `;
  try {
    const result = await runQuery(sql, [user_id]);
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Place order
app.post("/place-order", async (req, res) => {
  const { user_id } = req.body;
  try {
    const itemsRes = await runQuery(`
      SELECT c.cart_id, ci.product_id, ci.quantity, p.price
      FROM cart c
      JOIN cart_items ci ON c.cart_id = ci.cart_id
      JOIN products p ON ci.product_id = p.product_id
      WHERE c.user_id = :1
    `, [user_id]);

    const items = itemsRes.rows;
    if (items.length === 0) return res.send("Cart is empty");

    let total = 0;
    items.forEach(i => total += i.price * i.quantity);

    await runQuery("INSERT INTO orders (user_id, order_date, total_amount) VALUES (:1, SYSDATE, :2)", [user_id, total]);

    // Get last order_id
    const orderRes = await runQuery("SELECT MAX(order_id) as last_id FROM orders WHERE user_id = :1", [user_id]);
    const order_id = orderRes.rows[0].last_id;

    for (const item of items) {
      await runQuery("INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (:1, :2, :3, :4)",
        [order_id, item.product_id, item.quantity, item.price]);
    }

    // Clear cart (Oracle doesn't support JOIN in DELETE like MySQL as easily, using subquery)
    await runQuery(`
      DELETE FROM cart_items
      WHERE cart_id IN (SELECT cart_id FROM cart WHERE user_id = :1)
    `, [user_id]);

    res.send("Order placed successfully");
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Order history
app.get("/orders/:user_id", async (req, res) => {
  const user_id = req.params.user_id;
  const sql = `
    SELECT o.order_id, o.order_date, o.total_amount,
           p.p_name, oi.quantity, oi.price
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.user_id = :1
    ORDER BY o.order_id DESC
  `;
  try {
    const result = await runQuery(sql, [user_id]);
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Get all categories
app.get("/categories", async (req, res) => {
  try {
    const result = await runQuery("SELECT * FROM categories");
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Get products by category
app.get("/products/:category_id", async (req, res) => {
  try {
    const result = await runQuery("SELECT * FROM products WHERE category_id = :1", [req.params.category_id]);
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Add to wishlist
app.post("/wishlist", async (req, res) => {
  const { user_id, product_id } = req.body;
  try {
    await runQuery("INSERT INTO wishlist (user_id, product_id) VALUES (:1, :2)", [user_id, product_id]);
    res.send("Added to wishlist ❤️");
  } catch (err) {
    if (err.errorNum === 1) { // Unique constraint violation in Oracle
      res.send("Already in wishlist ❤️");
    } else {
      res.status(500).send(err.message);
    }
  }
});

// View wishlist
app.get("/wishlist/:user_id", async (req, res) => {
  const sql = `
    SELECT p.*
    FROM wishlist w
    JOIN products p ON w.product_id = p.product_id
    WHERE w.user_id = :1
  `;
  try {
    const result = await runQuery(sql, [req.params.user_id]);
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Save address
app.post("/address", async (req, res) => {
  const { user_id, city, state, country, pincode } = req.body;
  try {
    await runQuery("INSERT INTO address (user_id, city, state, country, pincode) VALUES (:1, :2, :3, :4, :5)",
      [user_id, city, state, country, pincode]);
    res.send("Address saved");
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Add a review
app.post("/reviews", async (req, res) => {
  const { user_id, product_id, rating, review_text } = req.body;
  try {
    await runQuery("INSERT INTO reviews (user_id, product_id, rating, review_text) VALUES (:1, :2, :3, :4)",
      [user_id, product_id, rating, review_text]);
    res.send("Review added");
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Get reviews for a product
app.get("/reviews/product/:pid", async (req, res) => {
  const sql = `
    SELECT r.rating, r.review_text, u.full_name
    FROM reviews r
    JOIN shop_users u ON r.user_id = u.user_id
    WHERE r.product_id = :1
  `;
  try {
    const result = await runQuery(sql, [req.params.pid]);
    res.json(result.rows);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Remove from wishlist
app.delete("/wishlist/:user_id/:product_id", async (req, res) => {
  try {
    await runQuery("DELETE FROM wishlist WHERE user_id = :1 AND product_id = :2",
      [req.params.user_id, req.params.product_id]);
    res.send("Removed from wishlist");
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Remove item from cart
app.delete("/cart/:user_id/:product_id", async (req, res) => {
  try {
    await runQuery(`
      DELETE FROM cart_items 
      WHERE cart_id IN (SELECT cart_id FROM cart WHERE user_id = :1)
      AND product_id = :2
    `, [req.params.user_id, req.params.product_id]);
    res.send("Item removed from cart");
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// Start server
const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT} (Oracle mode)`);
});