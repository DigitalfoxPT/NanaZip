# Sincronização e atualizações do NanaZip de DigitalfoxPT

O [workflow diário](https://github.com/DigitalfoxPT/NanaZip/actions/workflows/SyncStableRelease.yml) acompanha as versões estáveis do M2Team. No Windows, uma tarefa por utilizador consulta exclusivamente as [releases de DigitalfoxPT/NanaZip](https://github.com/DigitalfoxPT/NanaZip/releases/latest). O NanaZip pode estar fechado. Não há um serviço residente nem uma consulta à Microsoft Store.

| Etapa | Horário previsto | O que acontece |
| --- | --- | --- |
| GitHub Actions | 08h17 UTC, diariamente | Consulta a última release estável oficial. Se já foi publicada no fork, termina sem recompilar. |
| Compilação e publicação | Quando há uma versão nova | Integra a tag oficial, compila a versão personalizada, assina o MSIX e publica o ZIP. |
| Windows | 18h30 locais, diariamente | Verifica a release do fork, descarrega e instala apenas uma versão superior. |

Os horários são independentes. O GitHub pode atrasar a execução. Se a publicação terminar depois da verificação no PC, a atualização fica para a próxima execução. Se o computador estiver desligado ou sem sessão iniciada, o Windows tenta recuperar a execução em falta quando possível. É preciso acesso à Internet.

## Onde fazer alterações

- **main** contém a automação em [SyncStableRelease.yml](../.github/workflows/SyncStableRelease.yml), o [script de sincronização](../.github/scripts/sync_stable.py), os [testes](../.github/scripts/test_sync_stable.py) e esta pasta. Alterações à aplicação destinadas às versões estáveis devem estar em **custom-stable**.
- **custom-stable** mantém a barra de ferramentas personalizada, o instalador e a identidade do pacote. O workflow usa diretamente este ramo para integrar cada nova tag oficial. Se o ramo faltar, a sincronização para. Nesse caso, recuperar o ramo a partir do commit da última release personalizada antes de repetir a execução.
- O script consulta `M2Team/NanaZip/releases/latest`, exige uma tag com quatro números e o MSIX oficial correspondente. Ignora previews e commits individuais. Integra a tag com `git merge -X ours`, que prefere a versão local nos blocos em conflito. Preserva a pasta `.github` e valida a versão e a identidade. Rever conflitos e alterações visuais após mudanças importantes do original.
- O job `build` testa o instalador e compila o commit preparado. O job `publish` recebe o pacote sem assinatura numa máquina separada, assina-o e verifica-o. Publica primeiro um rascunho `vA.B.C.D-bf1`, com `NanaZip_A.B.C.D_Installer.zip` e `SHA256SUMS.txt`. Só depois marca a release como estável e mais recente. O workflow histórico `PublishInstallerRevision.yml` tem uma versão fixa e não faz parte deste processo.

## Ativar noutro PC

1. Usar a primeira release com a nova assinatura ou posterior. Confirmar a origem e o SHA-256 do ZIP, extrair e confirmar o certificado público com `Get-FileHash .\NanaZip.cer`. Comparar com o valor abaixo antes de autorizar o instalador.
2. Executar `Install.cmd` para instalar o pacote e estabelecer a confiança inicial no certificado. A release histórica 7.0.1882.0-bf1 ainda usa a chave anterior e não inclui os scripts. Nesse caso, instalar manualmente a primeira release com a chave persistente antes de ativar a tarefa. O PC configurado em 17 de dezembro de 2026 já recebeu os dois certificados.
3. Na pasta extraída, abrir o PowerShell com o utilizador que usa o NanaZip e executar o comando seguinte. Se o Windows bloquear ficheiros descarregados, rever os dois scripts e desbloqueá-los nas propriedades dos ficheiros.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Enable-NanaZipUpdates.ps1
```

O [script de ativação](Enable-NanaZipUpdates.ps1) copia [Update-NanaZip.ps1](Update-NanaZip.ps1) para `%LOCALAPPDATA%\DigitalfoxPT\NanaZipUpdater`, regista a tarefa com privilégios normais e executa-a de imediato. Repetir a ativação quando o próprio script mudar. As atualizações da aplicação não substituem o script local. Não executar `Read-SigningKey.ps1` no PC. É exclusivo do GitHub Actions.

## Verificar e resolver problemas

```powershell
$name = 'DigitalfoxPT-NanaZip-Update-' + [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$dir = Join-Path $env:LOCALAPPDATA 'DigitalfoxPT\NanaZipUpdater'
Get-AppxPackage BrunoFaria.NanaZip | Select-Object Version, Status
Get-ScheduledTaskInfo -TaskName $name
Get-Content "$dir\update.log" -Tail 10
# Verificar sem instalar
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$dir\Update-NanaZip.ps1" -CheckOnly
# Aplicar agora, se existir uma versao nova
Start-ScheduledTask -TaskName $name
```

- **O fork ficou atrasado.** Consultar os jobs em Actions e usar *Run workflow* no ramo main. Confirmar que o agendamento continua ativo. Se houver conflitos, resolvê-los em custom-stable. Não substituir o ramo pelo main do original. Uma release já publicada não é sobrescrita.
- **O PC ficou atrasado.** Verificar o registo, a rede e o certificado. Uma revisão `-bf2` com a mesma versão MSIX não provoca reinstalação. Se a aplicação estiver em uso, o Windows pode adiar o registo até a aplicação fechar. Uma falha de rede ou de validação deixa a versão instalada intacta e a tarefa volta a tentar na execução seguinte.
- **Desativar ou desinstalar.** Executar `Disable-ScheduledTask -TaskName $name` para suspender ou `Unregister-ScheduledTask -TaskName $name -Confirm:$false` para remover. Se a aplicação já tiver sido removida, a tarefa não a reinstala.

## Assinatura e renovação

O pacote deve manter `BrunoFaria.NanaZip` e `CN=Bruno Faria`. O atualizador compara o SHA-256 do ZIP com o digest do GitHub, extrai apenas o MSIX esperado e confirma assinatura válida, certificado, identidade e versão. Não executa scripts do ZIP nem importa certificados da Internet. A única exceção à chave persistente é o MSIX histórico 7.0.1882.0, identificado pelo hash exato e certificado anterior.

- O segredo de Actions `NANAZIP_SIGNING_PFX` contém o PFX privado em Base64 com palavra-passe vazia. O acesso ao segredo equivale ao acesso à chave. Nunca publicar o PFX, imprimir o segredo ou colocá-lo num artefacto. Restringir alterações aos workflows e rever quem tem permissão de escrita.
- SHA-256 do certificado público persistente em formato DER: `1C96645DA6F7C6243BDCE57B9FFFD52DC100FFC873924C01B3A1071DFE781FB2`.
- Impressão digital usada pelo SignTool: `E81595A4ACF999A59484C9EC485593386DB049C7`. Renovar antes de **17 de dezembro de 2031**. O GitHub não permite reler o valor de um segredo.
- Para rodar a chave, gerar um certificado de assinatura de código com o mesmo editor, distribuir e verificar o novo certificado público por um canal de confiança e instalá-lo em `LocalMachine\TrustedPeople`. Atualizar a impressão digital em [Read-SigningKey.ps1](Read-SigningKey.ps1), o SHA-256 em [Update-NanaZip.ps1](Update-NanaZip.ps1) e esta documentação. Atualizar as cópias locais da tarefa e o segredo antes da próxima publicação. Validar com *Run workflow*. Nunca desativar a verificação de assinatura para contornar um erro.

## Histórico do GitHub Actions

O [workflow de limpeza](../.github/workflows/CleanupWorkflowRuns.yml) corre todos os dias às 03h37 UTC. Pode também ser iniciado manualmente em [Actions](https://github.com/DigitalfoxPT/NanaZip/actions/workflows/CleanupWorkflowRuns.yml) no ramo `main`.

A limpeza abrange todos os workflows e ramos deste fork. Apaga as execuções concluídas cuja última atualização ocorreu há mais de 72 horas, incluindo os respetivos registos e artefactos. As execuções que ultrapassarem esse prazo entre verificações ficam até à limpeza seguinte. Guardar os dados de diagnóstico necessários antes desse prazo. As releases, os ficheiros publicados nas releases, as tags, os commits e os ficheiros dos workflows são preservados.
