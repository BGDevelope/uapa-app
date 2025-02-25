import express from "express";
import userRouter from "./src/routers/auth/routesUsers.js";
import testRouter from "./src/routers/auth/routesTest.js";
import cors from "cors";

const app = express();

app.use(cors());

app.use(express.json());

app.use("/auth", userRouter);
app.use("/test", testRouter);

app.listen(3000, "0.0.0.0", () => {
  console.log("Servidor corriendo en puerto 3000");
});
