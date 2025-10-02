# Dicionário de Dados – Ocorrências Policiais

Este repositório contém informações e documentação referente aos **dados de ocorrências policiais** exportados do sistema **Registro Digital de Ocorrências (R.D.O.)**, utilizado pelas delegacias de polícia do Estado de São Paulo.

## Metodologia

- Os dados são provenientes do sistema **R.D.O.**, implantado gradualmente em todas as unidades policiais do Estado, alcançando 100% dos municípios apenas em **2010**.
- As tabelas e campos estão em constante aperfeiçoamento, podendo sofrer alterações para refletir mudanças nas dinâmicas criminais ou melhorias no atendimento.
- Cada linha da base de dados corresponde a **uma pessoa, natureza ou objeto** registrado em um boletim.  
  > Isso significa que um mesmo BO pode aparecer em várias linhas, dependendo do número de registros vinculados.  
- Para identificar corretamente ocorrências únicas, deve-se eliminar duplicidades considerando os campos:
  - **NOME_DELEGACIA**
  - **ANO_BO**
  - **NUM_BO**
- Os campos que podem identificar pessoas estão protegidos pela **Lei de Acesso à Informação (Lei nº 12.527/2011, art. 31)**.
- Os números de BOs não representam estatística criminal oficial. Para estatísticas criminais oficiais do Estado, consulte: [www.ssp.sp.gov.br](http://www.ssp.sp.gov.br).

---

## Dicionário de Dados

A tabela abaixo descreve os principais campos disponíveis na base:

| **Campo** | **Descrição** |
|-----------|---------------|
| ID_DELEGACIA | Código da delegacia responsável pelo registro |
| NOME_DEPARTAMENTO | Departamento responsável pelo registro |
| NOME_SECCIONAL | Delegacia Seccional responsável pelo registro |
| NOME_DELEGACIA | Delegacia responsável pelo registro |
| CIDADE | Cidade de Registro |
| ANO_BO | Ano do BO |
| NUM_BO | Número do BO |
| NOME_DEPARTAMENTO_CIRC | Departamento de Circunscrição |
| NOME_SECCIONAL_CIRC | Seccional de Circunscrição |
| NOME_DELEGACIA_CIRC | Delegacia de Circunscrição |
| NOME_MUNICIPIO_CIRC | Município da Delegacia de Circunscrição |
| DESCR_TIPO_BO | Tipo de Documento |
| DATA_OCORRENCIA_BO | Data da Ocorrência |
| HORA_OCORRENCIA_BO | Hora da Ocorrência |
| DESCR_PERIODO | Período da Ocorrência |
| DATA_INICIAL_OCORR_INCERTA | Data Inicial Incerta da Ocorrência |
| DATA_FINAL_OCORR_INCERTA | Data Final Incerta da Ocorrência |
| DATA_COMUNICACAO_BO | Data da Comunicação |
| HORA_COMUNICACAO_BO | Hora da Comunicação |
| FLAG_STATUS | Indica se é crime consumado ou tentado |
| RUBRICA | Natureza jurídica da ocorrência |
| DESCR_CONDUTA | Tipo de local ou circunstância que qualifica a ocorrência |
| DESDOBRAMENTO | Desdobramentos jurídicos envolvidos |
| BAIRRO | Bairro da Ocorrência |
| DESCR_TIPOLOCAL | Grupo de tipos de locais do fato |
| DESCR_SUBTIPOLOCAL | Subgrupo de locais, vinculado ao tipo de local |
| CEP | Código de Endereçamento Postal |
| LOGRADOURO | Logradouro dos fatos |
| NUMERO_LOGRADOURO | Número do logradouro dos fatos |
| LOGRADOURO_REFERENCIA | Logradouro de referência |
| NUMERO_LOGRADOURO_REFERENCIA | Número do logradouro de referência |
| LATITUDE | Latitude da ocorrência |
| LONGITUDE | Longitude da ocorrência |
| DESCR_TIPO_PESSOA | Enquadramento da pessoa na ocorrência |
| FLAG_VITIMA_FATAL | Indica se a pessoa é vítima fatal (S/N) |
| DESCR_ESTADO_CIVIL | Estado civil |
| SEXO_PESSOA | Sexo |
| IDADE_PESSOA | Idade |
| COR_CUTIS | Cor da pele |
| DESCR_GRAU_INSTRUCAO | Grau de escolaridade |
| DESCR_PROFISSAO | Profissão |
| CONT_PESSOA | Número de ordem de registro da pessoa no BO |
| DESCR_RELACIONAMENTO | Relação entre vítima e autor |
| FLAG_INTOLERANCIA | Indica se houve intolerância (S/N) |
| TIPO_INTOLERANCIA | Tipo de intolerância |
| DESCR_TOXICO | Descrição do entorpecente apreendido |
| DESCR_UNIDADE | Unidade de medida do entorpecente |
| QTDE_ENCONTRADA | Quantidade apreendida |
| DATAHORA_IMPRESSAO_BO | Data-Hora da impressão do BO |
| CONT_ENTORPECENTE | Número de ordem do entorpecente no BO |
| FLAG_FLAGRANTE | Indica se houve flagrante (S/N) |
| DESCR_MODO_OBJETO | Situação do objeto |
| DESCR_TIPO_OBJETO | Tipo do objeto (categoria) |
| DESCR_SUBTIPO_OBJETO | Subtipo do objeto |
| CONT_OBJETO | Identificação do objeto |
| DESCR_TIPO_VEICULO | Tipo do veículo |
| DESCR_OCORRENCIA_VEICULO | Envolvimento do veículo na ocorrência |
| DESCR_MARCA_VEICULO | Marca/modelo do veículo |
| ANO_FABRICACAO | Ano de fabricação |
| DESCR_COR_VEICULO | Cor do veículo |

---
