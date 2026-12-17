# Variante complète d'Open Terminal : Python scientifique, LibreOffice, LaTeX,
# Chromium, bureau XFCE. Le tag est suivi : chaque reconstruction (déclenchée
# par un changement de version de l'app) récupère la dernière image publiée.
FROM ghcr.io/open-webui/open-terminal:latest

# L'image amont tourne en `user` ; le point d'entrée de l'app a besoin de root
# pour lire /data/options.json, préparer /data/home puis céder les privilèges.
USER root

COPY run.sh /usr/local/bin/ha-run.sh
RUN chmod 0755 /usr/local/bin/ha-run.sh

ENTRYPOINT ["/usr/local/bin/ha-run.sh"]
CMD ["run"]
