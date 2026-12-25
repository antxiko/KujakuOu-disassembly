# Kujaku Ou (Pony Canyon, 1988) para MSX2 - desensamblado
#
# Un disquete de 720 KB. Arranca con MSX-DOS, pero COMMAND.COM no es el del sistema: es el arranque del juego. MAIN.COM es un interprete:
# las siete fases estan escritas en un lenguaje propio de 93 ordenes (VSDAT1-7.COM y STDATA.COM), que tools/guion.py desmonta.
#
# El orden: sacar los ficheros del disco -> trazar el codigo y generar los listados -> ensamblarlos, volver a montar el disco y comprobar
# que sale byte a byte -> las comprobaciones que el reensamblado NO cubre.
# El disco no se distribuye: hace falta en la raiz como kujakuou.dsk, y `make comprueba` verifica su sha256.
WORK  := work
SHA    = 5169b156e495b08231cff377b9b1af452611d74c716408f706638f71b096fd4b
PIEZAS = python3 tools/piezas.py
# el python con PIL, numpy y lameenc: para los tests del juego, las imagenes y el sonido
PYIMG ?= $(firstword $(wildcard $(LOCALAPPDATA)/Programs/Python/Python313/python.exe) python3)
SALIDA ?= $(WORK)/web

all: listado verify sanity

kujakuou.dsk:
	@echo "Falta $@, y este repositorio NO lo distribuye: es el disco de 737280 bytes de Kujaku Ou (Pony Canyon) para MSX2."
	@false

comprueba: kujakuou.dsk
	@echo "$(SHA)  kujakuou.dsk" | shasum -a 256 -c -

trace: comprueba
	@python3 tools/disco.py saca
	@$(PIEZAS) traza

listado: trace
	@$(PIEZAS) lista

# La prueba que decide si el desensamblado es fiable: cada listado da su fichero, y con ellos sale el disco entero.
verify: comprueba
	@$(PIEZAS) ensambla
	@echo "== el disco, montado con lo reensamblado =="
	@python3 tools/monta.py $(WORK)/monta

# Lo que el reensamblado NO puede cazar: datos leidos como codigo, bytes sin explicar, rutinas sin nombre y textos sin traducir.
sanity: trace
	@$(PIEZAS) mira
	@echo "== todos los textos, traducidos =="
	@python3 tools/textos.py comprueba

test:
	@python3 -m unittest tests.test_listado -v
	@$(PYIMG) -m unittest tests.test_juego -v

.PHONY: all comprueba trace listado verify sanity test

# La web: docs/ con Jekyll.
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
