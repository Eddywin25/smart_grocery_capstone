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

## Model configuration

| Setting | Verified / intended value |
|---|---|
| Architecture | MobileNetV2 feature extractor |
| Input dimensions | 224 × 224 × 3 RGB (confirmed in Keras model config) |
| Input preprocessing | `tf.keras.applications.mobilenet_v2.preprocess_input` (training pipeline) |
| Input values | float32 normalized to [-1, 1] (training pipeline) |
| Output | 20-unit softmax (confirmed in Keras model config) |
| TFLite file size | 8,988,336 bytes (8.57 MiB) |

The Keras model configuration confirms a 224 × 224 × 3 input, a MobileNetV2 feature extractor, and a 20-unit softmax output. The supplied TFLite binary has not yet been inspected with a TFLite interpreter, so its actual runtime tensor shapes, data types, and quantization parameters must still be verified before implementation.

## Final evaluation

The supplied final 20-class model was evaluated on 1,341 test images:

| Metric | Result |
|---|---:|
| Accuracy | 83.22% |
| Macro F1 | 0.7717 |
| Weighted F1 | 0.8316 |
| TFLite file size | 8.57 MiB |
| Keras model file size | 9.46 MiB |

Per-class F1:

| Class | F1 | Support |
|---|---:|---:|
| Apple | 0.872 | 276 |
| Avocado | 0.861 | 40 |
| Banana | 0.966 | 44 |
| Carrots | 0.909 | 42 |
| Cucumber | 0.923 | 27 |
| Kiwi | 0.841 | 45 |
| Lemon | 0.556 | 41 |
| Lime | 0.561 | 30 |
| Mango | 0.452 | 31 |
| Melon | 0.919 | 153 |
| Mushroom | 0.927 | 39 |
| Onion | 0.761 | 37 |
| Orange | 0.537 | 56 |
| Peach | 0.882 | 36 |
| Pear | 0.839 | 108 |
| Pepper | 0.973 | 110 |
| Potato | 0.925 | 70 |
| Plum | 0.457 | 22 |
| Red-Grapefruit | 0.357 | 34 |
| Tomato | 0.915 | 100 |

The weakest classes are Red-Grapefruit, Mango, Plum, Lemon, Lime, and Orange. The confusion matrix shows notable overlap between Orange and Red-Grapefruit, and between Lime and Mango. Keep the app's confidence-based review/Gemini fallback; do not treat overall accuracy as a guarantee for every class. No confidence threshold change is justified from this report alone.

## Integration notes

- This is a single-item image classifier, not an object detector.
- It does not identify multiple items in one image or estimate quantities.
- Treat predictions as suggestions that require user confirmation.
- The team's existing recognition coordinator and Gemini integration should remain the app-level routing layer.
- The 20-class model should be integrated as the local classifier implementation behind that existing pipeline, with its preprocessing and label order preserved.
- Do not use the separate 1,001-class ImageNet label list as this model's output mapping.
- Package only the TFLite runtime artifact in the app; the Keras file is the source/training artifact and should not be bundled.

## Artifact status

The final `.keras` and `.tflite` files have been supplied in this conversation. The TFLite file is the intended mobile runtime artifact. The TFLite binary has not yet been committed to the repository or inspected with a TFLite interpreter. Before app integration, verify its actual input/output tensor shapes and types, quantization parameters, preprocessing parity, and run inference with a TFLite interpreter. On-device latency, memory/battery impact, and Android behavior remain unmeasured.
