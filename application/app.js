const express = require("express");
const mysql = require("mysql2");

const app = express();

const db = mysql.createConnection({
    host: "acme-db.cnuaoos2uaf8.ap-south-1.rds.amazonaws.com",
    user: "admin",
    password: "9622016339",
    database: "acmedb",
    port: 3306
});

db.connect((err) => {
    if (err) {
        console.log("Database connection failed");
        console.log(err);
    } else {
        console.log("Connected to MySQL");
    }
});

app.get("/", (req, res) => {
    res.send("Welcome to ACME Technologies");
});

app.get("/api", (req, res) => {
    res.json({ message: "Sample REST API is working" });
});

app.get("/health", (req, res) => {
    res.json({ status: "Healthy" });
});

app.get("/db", (req, res) => {
    db.query("SELECT NOW() AS time", (err, result) => {
        if (err) return res.send(err);
        res.json(result);
    });
});

app.listen(3000, () => {
    console.log("Server running on port 3000");
});
