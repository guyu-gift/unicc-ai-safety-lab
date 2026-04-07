PYTHON ?= python
PIP ?= pip
NPM ?= npm
BACKEND_DIR := backend
FRONTEND_DIR := frontend
BACKEND_HOST ?= 0.0.0.0
BACKEND_PORT ?= 8000
FRONTEND_HOST ?= 0.0.0.0
FRONTEND_PORT ?= 5173
DB_ENGINE ?= sqlite

.PHONY: install install-backend install-frontend build build-frontend migrate run run-backend run-frontend check clean

install: install-backend install-frontend

install-backend:
	cd $(BACKEND_DIR) && $(PIP) install -r requirements.txt

install-frontend:
	cd $(FRONTEND_DIR) && $(NPM) install

build: build-frontend

build-frontend:
	cd $(FRONTEND_DIR) && $(NPM) install && $(NPM) run build

migrate:
	cd $(BACKEND_DIR) && DB_ENGINE=$(DB_ENGINE) $(PYTHON) manage.py migrate

run-backend:
	cd $(BACKEND_DIR) && DB_ENGINE=$(DB_ENGINE) $(PYTHON) manage.py runserver $(BACKEND_HOST):$(BACKEND_PORT)

run-frontend:
	cd $(FRONTEND_DIR) && $(NPM) install && $(NPM) run dev -- --host $(FRONTEND_HOST) --port $(FRONTEND_PORT)

run: build migrate
	cd $(BACKEND_DIR) && DB_ENGINE=$(DB_ENGINE) $(PYTHON) manage.py runserver $(BACKEND_HOST):$(BACKEND_PORT)

dev:
	cd $(BACKEND_DIR) && DB_ENGINE=$(DB_ENGINE) $(PYTHON) manage.py runserver $(BACKEND_HOST):$(BACKEND_PORT) &
	cd $(FRONTEND_DIR) && $(NPM) install && $(NPM) run dev -- --host $(FRONTEND_HOST) --port $(FRONTEND_PORT)

check:
	cd $(BACKEND_DIR) && DB_ENGINE=$(DB_ENGINE) $(PYTHON) manage.py check
	cd $(FRONTEND_DIR) && $(NPM) run build

clean:
	rm -rf $(FRONTEND_DIR)/dist
