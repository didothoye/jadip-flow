#!/bin/bash
# Purge d'un dossier de clés hors site selon la date AAAA-MM-JJ écrite dans le NOM du fichier.
# POURQUOI : rclone garde la date de modification du fichier d'origine ; « --min-age » effaçait donc
# aussitôt la copie du jour d'un .env inchangé depuis longtemps (constaté le 13/12/2026).
# Un fichier sans date dans son nom n'est jamais effacé.
# Usage : purge_secrets_par_date.sh b2-crypt:secrets/<app> <jours>   (SIMULER=1 : n'efface rien)
set -euo pipefail
DEST=$1; JOURS=$2
case "$DEST" in b2-crypt:secrets/?*) ;; *) echo "dossier refusé : $DEST"; exit 1;; esac
[ -f /root/.rclone-crypt-secrets ] && { set -a; . /root/.rclone-crypt-secrets; set +a; }
LIMITE=$(date -d "$JOURS days ago" +%F)
LISTE=$(rclone lsf "$DEST" --files-only)
while IFS= read -r f; do
  [[ "$f" =~ ([0-9]{4}-[0-9]{2}-[0-9]{2}) ]] || continue
  [[ "${BASH_REMATCH[1]}" < "$LIMITE" ]] || continue
  echo "purge (> $JOURS jours) : $DEST/$f"
  [ "${SIMULER:-0}" = 1 ] || rclone deletefile "$DEST/$f" --quiet </dev/null
done <<< "$LISTE"
