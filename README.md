# PoC Drive Auto Upload

Prova de conceito que detecta automaticamente a conexão de um dispositivo de
armazenamento (pendrive, HD externo, etc.) em uma máquina Linux, monta a
partição em modo somente leitura e dispara um pipeline que simula o envio dos
arquivos encontrados para um serviço de upload (ex.: NAS / S3 via LocalStack),
com notificação em um canal do Slack.

## Como funciona

1. **`udev`** detecta a criação de uma nova partição de bloco (`ACTION=="add"`,
   `SUBSYSTEM=="block"`, `DEVTYPE=="partition"`) e dispara, via `systemd`, uma
   instância do serviço `poc-drive-test@.service` para aquele dispositivo.
2. **`systemd`** (unit template) executa `run_pipeline.sh` passando o nome do
   dispositivo (ex.: `sdb1`) como argumento.
3. **`run_pipeline.sh`**:
   - monta o dispositivo em `/media/test_<nome>` (somente leitura);
   - executa `mock_uploader.py` apontando para o ponto de montagem;
   - ao final (sucesso ou falha), desmonta e remove o diretório de montagem.
4. **`mock_uploader.py`** varre o ponto de montagem, conta os arquivos
   encontrados (com destaque para arquivos `.mcap`) e imprime no log uma
   simulação de upload para NAS/S3, no formato de mensagem de um bot do Slack
   (`#jackson`).

## Arquivos

| Arquivo | Descrição |
|---|---|
| `install.sh` | Instala os scripts em `/opt/poc-drive-test`, cria a unit `systemd` (`poc-drive-test@.service`) e a regra `udev` (`99-poc-drive.rules`), e recarrega os daemons. Requer `root`. |
| `run_pipeline.sh` | Monta o dispositivo informado, executa o simulador de upload e garante a desmontagem/limpeza ao final (via `trap`). |
| `mock_uploader.py` | Simula o processo de upload: lista os arquivos do drive, conta os `.mcap` e imprime um log de progresso simulado (não faz upload real). |

## Instalação

```bash
sudo ./install.sh
```

O script:
- copia `mock_uploader.py` e `run_pipeline.sh` para `/opt/poc-drive-test`;
- cria `/etc/systemd/system/poc-drive-test@.service`;
- cria `/etc/udev/rules.d/99-poc-drive.rules`;
- recarrega as regras do `udev` e o `systemd`.

## Uso

Após a instalação, basta conectar um dispositivo de armazenamento na máquina.
O pipeline é disparado automaticamente pelo `udev`.

Para acompanhar a execução em tempo real:

```bash
journalctl -u 'poc-drive-test@*' -f
```

### Execução manual (sem conectar um dispositivo)

Também é possível rodar o pipeline manualmente para um dispositivo já
conectado, informando o nome da partição (ex.: `sdb1`):

```bash
sudo /opt/poc-drive-test/run_pipeline.sh sdb1
```

Ou, para testar apenas o simulador de upload contra um diretório qualquer:

```bash
python3 mock_uploader.py /caminho/para/pasta
```

## Observações

- `mock_uploader.py` é apenas uma simulação: não realiza upload real para
  NAS/S3/Slack, apenas imprime mensagens de log no formato esperado dessas
  integrações.
- O dispositivo é sempre montado em modo somente leitura (`-o ro`) e
  desmontado automaticamente ao final da execução, mesmo em caso de erro.
- É necessário rodar `install.sh` como `root`, pois o script grava arquivos em
  `/etc/systemd/system` e `/etc/udev/rules.d`.
