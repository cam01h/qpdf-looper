#!/bin/bash
set -u

# Ask for target folder
read -rp "Enter the folder containing the PDFs: " TARGET_DIR

# Ask for password (silent input)
read -rsp "Enter the PDF password: " PASSWORD
echo

# Move into target directory
cd "$TARGET_DIR" || { echo "Folder not found: $TARGET_DIR"; exit 1; }

mkdir -p locked

decrypted=0
skipped=0
skipped_files=()

# If there are no PDFs, don't literally loop over "*.pdf"
shopt -s nullglob

for f in *.pdf; do
  tmp="tmp_$f"

  # Try decrypt -> if it works, swap + archive original; if not, skip
  if qpdf --password="$PASSWORD" --decrypt "$f" "$tmp" >/dev/null 2>&1; then
    if mv -- "$f" "locked/$f" && mv -- "$tmp" "$f"; then
      ((decrypted++))
    else
      # If something odd happens during moves, treat as skipped and clean up tmp
      rm -f -- "$tmp"
      ((skipped++))
      skipped_files+=("$f")
    fi
  else
    rm -f -- "$tmp"
    ((skipped++))
    skipped_files+=("$f")
  fi
done

echo
echo "$decrypted PDFs decrypted, $skipped PDFs skipped"

if (( skipped > 0 )); then
  echo "Skipped PDFs:"
  for s in "${skipped_files[@]}"; do
    echo " - $s"
  done
fi
