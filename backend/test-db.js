import dbPool from "./src/db/db.js";

async function testConnection() {
  try {
    const connection = await dbPool.getConnection();
    console.log("✅ Conexión exitosa a MySQL");
    connection.release();
  } catch (error) {
    console.error("❌ Error de conexión:", error);
  }
}

testConnection();
