const mysql = require("mysql2");

const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "pap_db"
});

db.connect(err => {
  if (err) {
    console.log("MySQL Error:", err);
    return;
  }
  console.log("MySQL Connected!");
});

module.exports = db;
