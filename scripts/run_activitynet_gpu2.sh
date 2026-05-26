#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

DATASET="activitynet"
SHORT="act"
GPU="2"
BASE_CONFIG="configs/AutoSSVH_act.py"
BITS=(16 32 64)

mkdir -p "configs/generated" "run_logs/${DATASET}" "checkpoint/${DATASET}" "logs"

for BIT in "${BITS[@]}"; do
  GEN_CONFIG="configs/generated/AutoSSVH_${SHORT}_${BIT}bit.py"
  CONSOLE_LOG="run_logs/${DATASET}/${DATASET}_${BIT}bit_gpu${GPU}.out"

  python - "$BASE_CONFIG" "$GEN_CONFIG" "$BIT" <<'PY'
import pathlib
import sys

base_path = pathlib.Path(sys.argv[1])
out_path = pathlib.Path(sys.argv[2])
bit = int(sys.argv[3])

text = base_path.read_text()
override = f"""

# Auto-generated for bit-length sweep.
nbits = {bit}
save_dir = home_root + "checkpoint/" + dataset
file_path = f"{{save_dir}}/{{model_name}}_{{nbits}}bit"
log_path = f"{{home_root}}logs/{{dataset}}_{{nbits}}bit"
"""

out_path.parent.mkdir(parents=True, exist_ok=True)
out_path.write_text(text.rstrip() + override + "\n")
PY

  echo "[$(date '+%F %T')] Start ${DATASET} ${BIT}bit on GPU ${GPU}"
  python -u train.py --config "$GEN_CONFIG" --gpu "$GPU" 2>&1 | tee "$CONSOLE_LOG"
  echo "[$(date '+%F %T')] Done ${DATASET} ${BIT}bit on GPU ${GPU}"
done
