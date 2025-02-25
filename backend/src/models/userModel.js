import  pool from "../db/db.js"

const userModel = {
   async findByEmail(email) {
      const [rows] = await pool.query('SELECT * FROM users WHERE email = ?', [email])
      return rows.length ? rows[0] : null;
   },

   async create(name, email, hashedPassword){
      const [result] = await pool.query(
         "INSERT INTO users (name, email, password) VALUE (?,?,?)", [name, email, hashedPassword]
      );
      return result.insertId;
   }
}

export default userModel;