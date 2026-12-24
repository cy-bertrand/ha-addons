# NPMplus en app Home Assistant.
#
# L'image amont (NPMplus) est épinglée sur la version de l'app, jamais
# « latest » : elle ne bouge donc pas lors d'une simple reconstruction. Elle
# n'évolue que lorsque le robot .github/workflows/update-npmplus.yml ouvre une
# PR de mise à jour, qui aligne à la fois npmplus/config.yaml et la ligne FROM.
#
# run.sh est notre copie du point d'entrée de l'app d'origine
# (LuckyTriple7/HA-AddOns, licence MIT, voir LICENSE.md) : commentaires traduits
# en français, correctif set_real_ip_from intégré.
FROM docker.io/zoeyvid/npmplus:2026-12-19-r1

COPY run.sh /run.sh
COPY selftest.sh /selftest.sh
RUN chmod 0755 /run.sh /selftest.sh

ENTRYPOINT ["/run.sh"]
