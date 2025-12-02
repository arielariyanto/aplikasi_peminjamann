const express = require("express");
const router = express.Router();
const db = require("../config/db");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

/* ------------------------------------------
   REGISTER STEP 1 (EMAIL & PASSWORD)
------------------------------------------- */
router.post("/signUpStep1", (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.json({ status: false, message: "Email dan password wajib diisi!" });
  }

  const hashedPassword = bcrypt.hashSync(password, 10);

  const sql = "INSERT INTO users (email, password) VALUES (?, ?)";
  db.query(sql, [email, hashedPassword], (err, result) => {
    if (err) {
      return res.json({ status: false, message: "Email sudah digunakan / error DB" });
    }

    res.json({
      status: true,
      message: "Step 1 berhasil! Silakan lanjut isi profile.",
      userId: result.insertId
    });
  });
});

/* ------------------------------------------
   REGISTER STEP 2 (UPDATE BIODATA)
------------------------------------------- */
router.post("/signUpStep2", (req, res) => {
  const { userId, nama, kelas, role, no_telepon } = req.body;

  if (!userId) {
    return res.json({ status: false, message: "User ID tidak ditemukan!" });
  }

  const sql = `
    UPDATE users 
    SET nama = ?, kelas = ?, role = ?, no_telepon = ?
    WHERE id = ?
  `;

  db.query(sql, [nama, kelas, role, no_telepon, userId], (err, result) => {
    if (err) return res.json({ status: false, message: "Error DB" });

    res.json({
      status: true,
      message: "Biodata selesai! Akun sudah lengkap."
    });
  });
});

/* ------------------------------------------
   LOGIN
------------------------------------------- */
router.post("/signIn", (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.json({ status: false, message: "Email dan password wajib diisi!" });
    }

    const sql = "SELECT * FROM users WHERE email = ?";
    db.query(sql, [email], (err, data) => {
      if (err) {
        console.error("DB error:", err); // log error DB
        return res.json({ status: false, message: "Terjadi error di database" });
      }

      if (data.length === 0) {
        return res.json({ status: false, message: "Email tidak ditemukan!" });
      }

      const user = data[0];
      console.log("Hash dari DB:", user.password); // cek hash password
      let passwordMatch = false;

      try {
        passwordMatch = bcrypt.compareSync(password, user.password);
      } catch (bcryptErr) {
        console.error("Error bcrypt:", bcryptErr);
        return res.json({ status: false, message: "Error memverifikasi password" });
      }

      if (!passwordMatch) {
        return res.json({ status: false, message: "Password salah!" });
      }

      const token = jwt.sign(
        { id: user.id, email: user.email },
        "secretkeypap",
        { expiresIn: "1d" }
      );

      return res.json({
        status: true,
        message: "Login berhasil!",
        token,
        user: {
          id: user.id,
          email: user.email,
          nama: user.nama,
          kelas: user.kelas,
          role: user.role,
          no_telepon: user.no_telepon
        }
      });
    });
  } catch (error) {
    console.error("Login error:", error); // log error server
    return res.json({ status: false, message: "Terjadi kesalahan server" });
  }
});

router.get("/getUser/:id", (req, res) => {
  const userId = req.params.id;

  const sql = "SELECT id, nama, email, kelas, role, no_telepon FROM users WHERE id = ?";
  db.query(sql, [userId], (err, data) => {
    if (err) return res.status(500).json({ message: "Server error" });
    if (data.length === 0) return res.status(404).json({ message: "User tidak ditemukan" });

    res.json({ status: true, user: data[0] });
  });
});


router.put("/updateUser/:id", (req, res) => {
  const userId = req.params.id;
  const { nama, email, kelas, role, no_telepon } = req.body;

  const sql = `
    UPDATE users 
    SET nama = ?, email = ?, kelas = ?, role = ?, no_telepon = ?
    WHERE id = ?
  `;

  db.query(sql, [nama, email, kelas, role, no_telepon, userId], (err, result) => {
    if (err) return res.status(500).json({ message: "Gagal update user" });

    res.json({ status: true, message: "User berhasil diperbarui!" });
  });
});


router.delete("/deleteUser/:id", (req, res) => {
  const userId = req.params.id;

  const sql = "DELETE FROM users WHERE id = ?";

  db.query(sql, [userId], (err, result) => {
    if (err) return res.status(500).json({ message: "Gagal menghapus user" });

    res.json({ status: true, message: "User berhasil dihapus!" });
  });
});



module.exports = router;
