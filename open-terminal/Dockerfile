# Variante complète d'Open Terminal : Python scientifique, LibreOffice, LaTeX,
# Chromium, bureau XFCE.
#
# Le tag est ÉPINGLÉ sur la version de l'app, jamais « latest » : l'image ne
# bouge donc pas lors d'une simple reconstruction. Elle n'évolue que lorsque le
# robot .github/workflows/auto-update.yml ouvre une PR de mise à jour, qui
# aligne à la fois open-terminal/config.yaml et la ligne FROM ci-dessous.
FROM ghcr.io/open-webui/open-terminal:0.19.3

# L'image amont tourne en `user` ; le point d'entrée de l'app a besoin de root
# pour lire /data/options.json, préparer /data/home puis céder les privilèges.
USER root

COPY run.sh /usr/local/bin/ha-run.sh
RUN chmod 0755 /usr/local/bin/ha-run.sh

ENTRYPOINT ["/usr/local/bin/ha-run.sh"]
CMD ["run"]
