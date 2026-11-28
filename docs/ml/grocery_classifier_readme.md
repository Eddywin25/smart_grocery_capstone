# Grocery image recognition model

## Purpose

This document records the application-facing contract for the separately trained 20-class produce classifier. It is intended to be integrated into the team's recognition pipeline rather than replacing the existing scanner, Gemini, or barcode services.

## Output labels

The model's output indices must map to these labels in exactly this order:

0. Apple
1. Avocado
2. Banana
3. Carrots
4. Cucumber
5. Kiwi
6. Lemon
7. Lime
8. Mango
9. Melon
10. Mushroom
11. Onion
12. Orange
13. Peach
14. Pear
15. Pepper
16. Potato
17. Plum
18. Red-Grapefruit
19. Tomato

Satsumas is not part of this final 20-class mapping; Plum is included.

The machine-readable mapping is stored in `assets/ml/grocery_labels.json`.

## Training configuration

The current training notebook defines the following intended configuration:

| Setting | Intended value |
|---|---|
| Architecture | MobileNetV2 |
| Input dimensions | 224 × 224 RGB |
| Input preprocessing | `tf.keras.applications.mobilenet_v2.preprocess_input` |
| Input values | float32, normalized to [-1, 1] |
| Output | 20-class softmax |

These are training-pipeline settings, not yet verified properties of a final exported TensorFlow Lite artifact. The exported model's actual tensor dimensions, data types, and quantization parameters must be inspected before wiring it into the app.

## Integration notes

- This is a single-item image classifier, not an object detector.
- It does not identify multiple items in one image or estimate quantities.
- Treat predictions as suggestions that require user confirmation.
- The team's existing recognition coordinator and Gemini integration should remain the app-level routing layer.
- The 20-class model should be integrated as the local classifier implementation behind that existing pipeline, with its preprocessing and label order preserved.
- Do not use the separate 1,001-class ImageNet label list as this model's output mapping.

## Artifact status

The final trained TensorFlow Lite artifact has not yet been supplied and validated in the project. Do not add a placeholder model file or claim on-device inference is complete until the actual export is available.

After export, record the measured model file size, evaluation accuracy, and on-device performance, and verify preprocessing parity against the training notebook.
