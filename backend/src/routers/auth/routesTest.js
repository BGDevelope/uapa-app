// routesTest.js
import express from "express";
import TestController from "../../controllers/testControllets.js";

const router = express.Router();

router.post("/level_test", TestController.submitTestResult);

export default router;
