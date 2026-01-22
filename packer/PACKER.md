# Packer
packer -h mostra todos os comandos da CLI

## Comands CLI

### init
Inicializa o Packer no template e faz o download dos plugins definidos no arquivo Packer </br>
```
    packer {
        required_plugins {
            happycloud = {
                version = ">= 2.7.0"
                source = "github.com/hashicorp/happycloud"
            }
        }
    }
```
#### Opções do comando
- upgrade: Atualize os plugins instalados para a versão mais recente disponível
- force: força a reinstalação dos plugins, mesmo se já tiver instalado

##### Extras:
- Diretório de instalação
1. Diretório de instalação de plugins no UNIX: $HOME/.config/packer/plugins
2. Diretório de instalação de plugins no Windows: %APPDATA%\packer.d\plugins
3. Definir você mesmo o diretório de instalação: PACKER_PLUGIN_PATH </br>
        3.1 PACKER_PLUGIN_PATH takes precedence over PACKER_CONFIG_DIR/plugins

## plugins 
```
    packer plugins install github.com/hashicorp/my-plugin 1.0.1
    packer plugins installed
    packer plugins remove github.com/hashicorp/happycloud v1.2.3
    packer plugins required require.pkr.hcl
```

1. install: instala a versão latest de plugin </br>
    1.1 --path: caminho para um binário de plugin
    1.2 --force: força o packer a reinstalar o plugin
2. installed: lista todos os plugins instalados
3. remove: remove um plugin
    3.1 remove todos: packer plugins installed | xargs -n1 packer plugins remove
4. required: lista de plugins obrigatórios de acordo com a configuração

## Build
Com base em um template, realiza o build definido no bloco build para gerar uma série de artefatos

### Opções do comando
- -color=false: tira as cores do output
- -debug: output de informações de debug
- -except=foo,bar,baz: executa todos os builds e post-processors exceto os informados. (Os post-processors seguidos do post-processor ignorados, serão ignorados também. É uma cadencia interrompida) </br>
        _"Any post-processor following a skipped post-processor will not run. Because post-processors can be nested in arrays a different post-processor chain can still run"_
- -force: força a execução de uma nova build quando os artefatos da build anterior impede uma nova build. Em geral, uma build que suporta ser "forçada", remove os artefatos gerados da build anterior
- -on-error=cleanup (default): o que fazer quando a etapa de provisioning falha. Apenas no provisioning, porque isso decide se a instancia deve continuar rodando ou ser interrompida pois pode gerar artefatos dentro dela, então não tem a ver com erro de post-processor, apenas no provisioning
        - cleanup: limpa os artefatos/máquina
        - abort: exit sem limpar, o que impele em rodar o proximo build com -force (pois -force limpa o build anterior)
        - ask: gera um prompt e espera eu decidir entre cleanup, abort ou retry o step falhado
        - run-cleanup-provisioner: abort e faz exit sem cleanup mas executa o error-cleanup-provisioner </br></br>
                **error-cleanup-provisioner**: é um provisioner chamado error-cleanup-provisioner. Executa se o provisioner que deveria funcionar, falha. Executa ações que o packer pode não saber executar antes da instancia terminar. </br>
                        _"Por exemplo, os usuários podem usar esse provisionador para garantir que a instância seja devidamente desvinculada de quaisquer serviços aos quais estava conectada durante a execução da compilação.</br>
                        Toy usage example for the error cleanup script:"_</br>
                        
        {
            "builders": [
                {
                "type": "null",
                "communicator": "none"
                }
            ],
            "provisioners": [
                {
                "type": "shell-local",
                "inline": ["exit 2"]
                }
            ],
            "error-cleanup-provisioner": {
                "type": "shell-local",
                "inline": ["echo 'rubber ducky'> ducky.txt"]
            }
        }
- -only=foo,bar,baz: roda apenas esses builds
- -parallel-builds=N: Limite de builds paralelas, 0 significa sem limites (default é 0)
- -timestamp-ui: cada output da ui terá prefixo data/hora RFC3339 
- -var: define uma variavel para seu template packer. Pode ser usada multiplas vezes. Uma forma útil é usar isso para definir os numeros de versoes da sua build
- -var-file: Define um template de variaveis em formato de arquivo
- -warn-on-undeclared-var: irá gerar um warning se tiver variaveis no arquivo de variaveis que não foram definidas em um bloco de variaveis no arquivo do template packer em si (precisa ter as mesmas varaiveis em ambos os arquivos). Por default packer build não gera warning se o var-file contém uma ou mais variáveis não declaradas.

## Console
Você experimenta a interpolação de variáveis. Acessarei variáveis do packer config que eu chamei no console ou provisionei com -var -var-file </br>
A partir da versão 1.4.2. Para HCL2 a partir de 1.6.0 </br>
```
packer console my_template.json

packer console --config-type=hcl2
```
### Opções do comando
- -var: definir variável para um tempalte
- -var-file: variaveis de um template de variáveis

### REPL (Read, Evaluate, Print, Loop)
Interface de linha de comando interativa que recebe um comando, o entende, printa o valor e volta novamento ao estado de receber um comando. Ex: BASH SHELL (Linux/MacOS) </br>
**REPL Commands do Packer** </br>
- help
- exit
- variables: variáveis lida do -var, -var-file

#### Usage do REPL
- repl session (JSON)
```
"variables":{
    "myvar": "asdfasdf"
},
...

packer console -var "myvar=fdsafdsa" -var-file myvars.json example_template.json
```
No shell do REPL, você acessa
```
> {{user `myvar`}}
asdfasdf

> {{user `myvar`}}-{{timestamp}}
asdfasdf-1559854396
```

- piped commands
Interpola sem precisar iniciar o modo REPL. Faça echo e "pipa" o resultado dentro do comando console
```
echo {{timestamp}} | packer console
```

- repl session (HCL2)
```
packer console folder/
packer console file.pkr.hcl
packer console --config-type=hcl2
```