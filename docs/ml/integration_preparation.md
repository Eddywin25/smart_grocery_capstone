# Integration preparation: 20-class model into the team recognition pipeline

This note is a handoff checklist for integrating the separately trained produce classifier into the team's existing recognition flow. It does not add a second scanner, recognition coordinator, camera pipeline, or cloud service.

## Existing team integration point

PR #29 supplies the app-level recognition architecture:

- `EdgeMlService` loads and runs the local TensorFlow Lite model.
- `RecognitionCoordinator.scanProduce(...)` decides whether to accept the local prediction or escalate to Gemini.
- `ProduceScanResult` is the shared result type consumed by the app.
- The barcode scanner remains a separate path for packaged goods.

The intended integration is to adapt the local `EdgeMlService` implementation to the 20-class model while preserving the coordinator and result contract. Do not add a parallel recognition service or scanner screen.

## What must change when the final model is supplied

1. **Model asset** — add the actual exported `.tflite` file to the agreed model asset location and update the Flutter asset declaration. Do not use an empty placeholder or PR #29's separate ImageNet MobileNet v1 artifact.
2. **Labels** — load the 20 labels in `assets/ml/grocery_labels.json` in numeric output-index order. The order is part of the model contract; do not alphabetize it or map through the 1,001-class ImageNet list.
3. **Tensor validation** — inspect the exported file before choosing the inference path. Verify input shape, output shape, tensor types, and quantization parameters. Expected training contract is input `[1, 224, 224, 3]`, output `[1, 20]`, RGB float32 with MobileNetV2 preprocessing. These are expectations, not yet verified export facts.
4. **Preprocessing parity** — PR #29 currently has a preprocessing helper that center-crops to a square and can prepare either uint8 or normalized float input. The training pipeline described for this model resizes images to 224 × 224 and applies MobileNetV2 preprocessing. Confirm the notebook's exact resize/crop behavior and match it exactly; do not assume center-cropping is equivalent.
5. **Output interpretation** — return the winning label and its model score through the existing `ProduceScanResult` type. Preserve the team's `RecognitionCoordinator` confidence-routing and Gemini fallback behavior unless the team explicitly changes its agreed threshold.
6. **User confirmation** — predictions remain suggestions for a single produce item. Keep the existing review/confirmation experience; do not turn the classifier into an object detector or claim it counts multiple items.

## Checks to run with the final artifact

- Label file has exactly 20 unique, non-empty labels and matches output indices 0–19.
- Input and output tensor shapes and types match the implemented preprocessing and output buffer.
- A known sample image produces a finite 20-value output; the winning index maps to the expected label.
- A local high-confidence prediction returns without a Gemini request.
- A low-confidence prediction escalates through the existing coordinator.
- If Gemini is unavailable, the existing local-result review fallback still works.
- Run Flutter analysis and tests, then test inference on a physical Android device.
- Record model file size, accuracy, and end-to-end scan response time for the project report.

## Not yet possible

Until the final `.tflite` artifact and final evaluation results are available, tensor validation, inference tests, measured model size, and device performance cannot be honestly completed. The current branch therefore contains the label mapping and this integration contract only.
