#!/usr/bin/env bash
# ═══════════════════════════════════════════════════
#  ENIC Connect — Production Mode (Aiven MySQL)
# ═══════════════════════════════════════════════════
echo "╔════════════════════════════════════════════╗"
echo "║       ENIC Connect — Aiven Mode            ║"
echo "║  Connecting to Aiven MySQL...              ║"
echo "╚════════════════════════════════════════════╝"

cd backend && SPRING_PROFILES_ACTIVE=aiven mvn spring-boot:run 
