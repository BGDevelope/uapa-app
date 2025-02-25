import bcrypt from "bcrypt";
import UserModel from "../models/userModel.js";

const AuthController = {
  async register(req, res) {
    try {
      const { name, email, password } = req.body;

      if (!name || !email || !password) {
        return res.status(400).json({ error: "Faltan campos requeridos" });
      }

      const existingUser = await UserModel.findByEmail(email);
      if (existingUser) {
        return res.status(400).json({ error: "El usuario ya existe" });
      }

      const hashedPassword = await bcrypt.hash(password, 10);
      const userId = await UserModel.create(name, email, hashedPassword);

      return res.status(201).json({
        message: "Usuario registrado correctamente",
        userId,
      });
    } catch (error) {
      console.error("Error en registro:", error);
      return res.status(500).json({ error: "Error interno del servidor" });
    }
  },

  async login(req, res) {
    try {
      const { email, password } = req.body;

      if (!email || !password) {
        return res.status(400).json({ error: "Faltan campos requeridos" });
      }

      const user = await UserModel.findByEmail(email);
      if (!user) {
        return res.status(400).json({ error: "Usuario no encontrado" });
      }

      const isValid = await bcrypt.compare(password, user.password);
      if (!isValid) {
        return res.status(400).json({ error: "Contraseña incorrecta" });
      }

      return res.status(200).json({ message: "Login exitoso", user });
    } catch (error) {
      console.error("Error en login:", error);
      return res.status(500).json({ error: "Error interno del servidor" });
    }
  }
};

export default AuthController;
