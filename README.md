<p align="center">
  <img src="banner.svg" alt="Netdiscover Scanner" width="100%">
</p>

# Netdiscover Scanner

Script em Bash para Kali Linux que faz varredura ARP com o [netdiscover](https://github.com/netdiscover-scanner/netdiscover) e identifica os dispositivos da sua rede local (celulares, TVs smart, câmeras WiFi, IoT e mais) pelo prefixo do endereço MAC.

> ⚠️ Use apenas em redes que são suas ou nas quais você tem autorização para fazer varreduras.

## Recursos

- **Scan avançado:** descobre os dispositivos da rede e identifica fabricante e tipo
- **Scan rápido:** varredura direta com o netdiscover
- **Monitoramento em tempo real:** acompanha a rede em modo passivo
- **Análise de dispositivo:** mostra IP, MAC, fabricante, sistema provável (pelo TTL), portas comuns abertas e status online/offline
- **Banco de assinaturas:** base de prefixos MAC (`device_signatures.csv`), criada na primeira execução, com opção de visualizar, buscar e adicionar dispositivos
- **Exportação:** salva os resultados em CSV
- **Seleção de interface:** detecta a interface de rede padrão automaticamente

## Requisitos

- Linux (testado no Kali)
- `netdiscover`
- Permissão de `sudo`

```bash
sudo apt update && sudo apt install netdiscover
```

## Uso

```bash
git clone https://github.com/DeuzimarViana/netdiscover-scanner.git
cd netdiscover-scanner
chmod +x netdiscover_scanner.sh
sudo ./netdiscover_scanner.sh
```

O menu principal oferece as opções de scan, monitoramento, análise de dispositivo, banco de dados, informações do sistema e exportação.
