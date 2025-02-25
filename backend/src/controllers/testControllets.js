// testController.js
import pool from "../db/db.js";

const TestController = {
  async submitTestResult(req, res) {
    try {
      // Extraemos los datos del body
      const { user_id, score, total_questions, level } = req.body;

      // Validamos que existan todos los campos requeridos
      if (!user_id || score === undefined || !total_questions || !level) {
        return res.status(400).json({ error: "Faltan campos requeridos" });
      }

      // Opcional: define un timestamp para el test (en milisegundos)
      const test_timestamp = Date.now();

      // Inserta el resultado en la tabla test_results
      const [result] = await pool.query(
        "INSERT INTO test_results (user_id, score, total_questions, level, test_timestamp) VALUES (?, ?, ?, ?, ?)",
        [user_id, score, total_questions, level, test_timestamp]
      );

      return res.status(201).json({
        message: "Resultado del test registrado",
        testResultId: result.insertId,
      });
    } catch (error) {
      console.error("Error en /test:", error);
      return res.status(500).json({ error: "Error interno del servidor" });
    }
  },
};

export default TestController;
