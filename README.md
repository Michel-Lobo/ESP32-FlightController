# ESP32-FlightController

O ESP32-FlightController é um hardware controlador de voo open source baseado em um microcontrolador ESP32 S3, usando o firmware Betaflight, com componentes eletrônicos de baixo custo e fácil aquisição. 

## Lista de componentes

- 1 ESP32 S3 Super mini;
- 1 GY 91 (Gyro/baro/acel);
- 1 Step down DC-DC;
- 1 Módulo GPS6V2(UART);
- 1 Receptor ELRS;
- 1 Resistor de 1K;
- 1 Resistor de 10k;
- 1 Bateria 4S;

## Esquema eletrônico

![Esquema eletrônico do ESP32-S3 Super Mini](images/esquema-esp32s3-super-mini.png)

## Pinout ESP32 Super Mini

![ESP32 Super Mini](images/pinout-esp32-super-mini.jpeg)

## Módulos

**Módulo giroscópio, acelerômetro e magnetômetro**

![GY-91](images/GY-91.jpeg)

**Módulo Step-down DC DC**

![MP1584E - Step down DC-DC](images/MP1584-Pinout.jpg)

**GPS M10**

## Tabela de conexões

| Módulo | Pino do módulo | Pino do ESP32-S3 | Local | Função |
|---|---|---|---|---|
| **GY-91** | 3V3 | 3V3 | Borda | Alimentação (ou VIN no 5V; use só um dos dois) |
| | GND | GND | Borda | Terra |
| | SCL | GPIO12 | Borda | SPI0 SCK |
| | SDA | GPIO11 | Borda | SPI0 MOSI |
| | SDO/SAO | GPIO13 | Borda | SPI0 MISO |
| | NCS | GPIO10 | Borda | CS do giroscópio/acelerômetro |
| | CSB | GPIO3 | Borda | CS do barômetro BMP280 |
| **Receptor ELRS** (CRSF) | 5V | 5V | Borda | Alimentação |
| | GND | GND | Borda | Terra |
| | TX | RX (GPIO44) | Borda | UART0 RX |
| | RX | TX (GPIO43) | Borda | UART0 TX (telemetria) |
| **GPS** | VCC | 5V | Borda | Alimentação (confira a tensão do seu módulo) |
| | GND | GND | Borda | Terra |
| | TX | GPIO9 | Borda | UART2 RX |
| | RX | GPIO8 | Borda | UART2 TX |
| | SDA / SCL | Não ligar | – | Bússola sem suporte nesta placa |
| **ESC 1** | Sinal | GPIO4 | Borda | Motor 1: traseiro direito |
| **ESC 2** | Sinal | GPIO5 | Borda | Motor 2: dianteiro direito |
| **ESC 3** | Sinal | GPIO6 | Borda | Motor 3: traseiro esquerdo |
| **ESC 4** | Sinal | GPIO7 | Borda | Motor 4: dianteiro esquerdo |
| **ESCs 1 a 4** | GND | GND | Borda | Terra comum, obrigatório |
| **BEC/regulador de 5 V** | 5V | 5V | Borda | Alimentação da placa |
| | GND | GND | Borda | Terra |
| **Divisor da bateria** (10k/1k) | Ponto central | GPIO1 | Borda | Tensão da bateria (máx. 3,3 V no pino) |
| | Terra | GND | Borda | Terra |
| **Sensor de corrente** (opcional) | Saída analógica | GPIO2 | Borda | Corrente (máx. 3,3 V no pino) |
| | GND | GND | Borda | Terra |
| **Buzzer ativo de 5 V** (opcional) | Via transistor NPN | GPIO21 | Pad inferior | Beeper (não ligar direto no pino) |

## Cuidados na montagem e ligações

Montem todo projeto usando placa perfura, conhecida também por placa universal ou placa de prototipagem. Minha recomentação é não usar prontoboard para montagem, pois costuma a ter problema com contatos elétricos e trazer mais dificuldade de montagem.

Procure iniciar a montagem pela parte de alimentação, dividindo o mesmo GND para os componentes. 
Escolha linhas de alimentação na placa para ser o 5v e GND, como estã na figura abaixo. Isso dá uma boa referência para medições e identificação de problemas com a alimentação. Use fios vermelho e preto para identificas o 5v e GND respectivamente.

![Placa perfurada](images/universal-pcb.png)

A ESP32 não fornece saidas de alta potência e por esse motivo a alimentação dos módulos são feitas pelo step down.

Antes de ligar a saida do step down no ESP32 faça o ajuste do trimpot deixando a tensão entre 5 e 5,2 volts.

Antes de ligar a bateria ao circuito faça uma checagem detalhada nas ligações e principalmente no divisor de tensão.


Faça montagem em etapas. Fiz da seguinte forma:
1. Conexão ESP32 e GY-92;
2. Ligação com o MP1584E;
3. GPS;
3. Divisor de tensão(Resistores de 1k e 10k);
4. Ligação com o ESC.

## Instalação de firmwame

O firmware é o programa que rodo no microcontrolador e executa todas as tarefas necessárias para que o voo seja mantido. Gravei um vídeo explicando os principais conceitos.



### Leitura de dados dos IMUs

## Controle dos motores

## Telemetria

  ## Estado da bateria

## VTX
