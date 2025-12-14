const express = require("express");
const sql = require("mssql");

const app = express();

app.use(express.json());
app.use(express.static("public"));

const dbConfig = {
  connectionString: process.env.DB_CONNECTION_STRING,
  options: {
    encrypt: true,
    trustServerCertificate: false
  }
};

app.get("/items", async (req, res) => {
  try {
    const pool = await sql.connect(dbConfig);
    const result = await pool.request()
      .query("SELECT value FROM Items ORDER BY id DESC");
    res.json(result.recordset);
  } catch (err) {
    console.error("DB ERROR:", err);
    res.status(500).json({ error: "DB error" });
  }
});

app.post("/items", async (req, res) => {
  const { value } = req.body;
  if (!value) return res.status(400).json({ error: "Missing value" });

  try {
    const pool = await sql.connect(dbConfig);
    await pool.request()
      .input("value", sql.NVarChar, value)
      .query("INSERT INTO Items (value) VALUES (@value)");
    res.json({ ok: true });
  } catch (err) {
    console.error("DB ERROR:", err);
    res.status(500).json({ error: "DB error" });
  }
});

const port = process.env.PORT || 3000;
app.listen(port, () => {
  console.log("Server running on port", port);
});
