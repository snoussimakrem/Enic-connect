#!/usr/bin/env bash
# ═══════════════════════════════════════════════════
#  ENIC Connect — Quick Start (Local H2 mode)
# ═══════════════════════════════════════════════════
echo "╔════════════════════════════════════════════╗"
echo "║        ENIC Connect — Local Mode           ║"
echo "╠════════════════════════════════════════════╣"
echo "║  Backend:  http://localhost:8080/api       ║"
echo "║  H2:       http://localhost:8080/api/h2-console ║"
echo "║  Frontend: open frontend/index.html        ║"
echo "╚════════════════════════════════════════════╝"

cd backend && SPRING_PROFILES_ACTIVE=local mvn spring-boot:run
