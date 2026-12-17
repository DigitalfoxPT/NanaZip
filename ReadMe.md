# ![NanaZip](Assets/NanaZip.png) NanaZip · DigitalfoxPT

[![Versão estável](https://img.shields.io/github/v/release/DigitalfoxPT/NanaZip?label=vers%C3%A3o&sort=date)](https://github.com/DigitalfoxPT/NanaZip/releases/latest)
[![Transferências](https://img.shields.io/github/downloads/DigitalfoxPT/NanaZip/total?label=transfer%C3%AAncias)](https://github.com/DigitalfoxPT/NanaZip/releases)
[![Sincronização](https://github.com/DigitalfoxPT/NanaZip/actions/workflows/SyncStableRelease.yml/badge.svg?branch=main)](https://github.com/DigitalfoxPT/NanaZip/actions/workflows/SyncStableRelease.yml)

Esta edição independente do [NanaZip](https://github.com/M2Team/NanaZip) acrescenta **texto ao lado dos ícones da barra de ferramentas** e acompanha as versões estáveis do projeto original. Permite comprimir e extrair ficheiros no Windows, incluindo a partir do menu de contexto do Explorador de Ficheiros.

**[Descarregar a versão estável](https://github.com/DigitalfoxPT/NanaZip/releases/latest)** · [Todas as versões](https://github.com/DigitalfoxPT/NanaZip/releases) · [Guia de atualizações](Updater/README.md)

## O que muda nesta edição

- Os botões principais mostram a ação à direita do ícone, no idioma da interface.
- Os botões de teste, desempenho (*Benchmark*) e patrocínio saíram da barra principal. O menu **Mais** mantém apenas as reticências (`…`).
- A aplicação mantém o nome **NanaZip**. O Windows identifica esta edição pelo editor **Bruno Faria** e pelo pacote `BrunoFaria.NanaZip`.

Podes manter a versão oficial instalada em simultâneo. Nesse caso, poderão aparecer duas entradas com o nome NanaZip no menu de contexto.

## Instalação

**Requisitos** — Windows 10 versão 2004 ou posterior, Windows 11 ou Windows Server 2022 ou posterior, em x64 ou ARM64.

1. Na [última release](https://github.com/DigitalfoxPT/NanaZip/releases/latest), descarrega o ficheiro `NanaZip_…_Installer.zip` e o ficheiro `SHA256SUMS.txt`. Escolhe o instalador em vez dos arquivos de código-fonte.
2. Na pasta das transferências, executa `Get-FileHash .\NanaZip_*_Installer.zip -Algorithm SHA256` no PowerShell. Confirma que o valor do ZIP escolhido coincide com o publicado em `SHA256SUMS.txt`.
3. Extrai todo o conteúdo do ZIP para a mesma pasta. Se já usas esta edição, termina as operações de compressão ou extração em curso. O instalador fecha a aplicação.
4. Executa `Install.cmd`. O Windows pede autorização de administrador para instalar o certificado autoassinado de Bruno Faria e o pacote MSIX. Confirma apenas se confiares na origem do pacote.

Se o menu de contexto não aparecer, reinicia o Explorador de Ficheiros.

## Atualizações

**No GitHub**, o [workflow diário](https://github.com/DigitalfoxPT/NanaZip/actions/workflows/SyncStableRelease.yml) verifica se a M2Team publicou uma nova versão estável. Quando encontra uma, integra a respetiva tag no ramo [custom-stable](https://github.com/DigitalfoxPT/NanaZip/tree/custom-stable), compila a edição personalizada, assina o pacote e publica a release neste repositório. As versões de pré-visualização ficam de fora.

**No Windows**, a atualização automática é opcional. Depois de [ativares a tarefa agendada](Updater/README.md), o Windows consulta apenas as releases de DigitalfoxPT/NanaZip todos os dias às 18h30 locais, mesmo com a aplicação fechada. Se encontrar uma versão superior, verifica o pacote e a assinatura antes de instalar. Se o NanaZip estiver em uso, a instalação pode ficar pendente até o fechares.

> [!IMPORTANT]
> O ZIP da versão `7.0.1882.0-bf1` ainda não inclui o atualizador e usa o certificado anterior. Se instalaste essa versão e ainda não configuraste a nova assinatura, instala manualmente a primeira release com o certificado persistente antes de ativares a tarefa. Nos pacotes que incluem `Enable-NanaZipUpdates.ps1`, segue o [guia de ativação](Updater/README.md).

## Desinstalação

Se ativaste as atualizações automáticas, [remove primeiro a tarefa agendada](Updater/README.md#verificar-e-resolver-problemas). Depois, executa `Uninstall.cmd` na pasta do instalador correspondente à versão instalada para remover a aplicação e o certificado desse pacote.

## Código e créditos

O ramo [main](https://github.com/DigitalfoxPT/NanaZip/tree/main) contém a documentação e a automação. O ramo [custom-stable](https://github.com/DigitalfoxPT/NanaZip/tree/custom-stable) contém o código usado nas compilações personalizadas. Para consultar o código exato de uma versão publicada, abre a respetiva tag em [Releases](https://github.com/DigitalfoxPT/NanaZip/releases).

Esta edição deriva do [NanaZip da M2Team](https://github.com/M2Team/NanaZip), desenvolvido por Kenji Mouri e pelos [colaboradores do projeto](Documents/People.md), com base no [7-Zip](https://www.7-zip.org/) de Igor Pavlov. Consulta as [licenças e os avisos de direitos de autor](License.md).
