# 初期化
.PHONY: setup
setup:
	mise trust
	$(MAKE) clean

.PHONY: clean
clean:
	mise install
	mise exec -- flutter clean
	mise exec -- flutter pub get
