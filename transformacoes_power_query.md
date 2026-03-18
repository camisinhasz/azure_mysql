# Transformações Power Query — azure_company

Passo a passo completo das transformações realizadas no Power BI após conexão com o MySQL no Azure.

---

## 1. Verificar cabeçalhos e tipos de dados

Na aba **Transformar → Detectar Tipo de Dados**, verificar cada tabela:

| Tabela | Coluna | Tipo correto |
|---|---|---|
| employee | Salary | Número Decimal Fixo |
| employee | Bdate | Data |
| works_on | Hours | Número Decimal |
| department | Mgr_start_date | Data |
| project | Pnumber | Número Inteiro |

Renomear cabeçalhos para português onde necessário (botão direito → Renomear).

---

## 2. Modificar valores monetários para Double preciso

Na tabela `employee`, selecionar a coluna `Salary`:
- Transformar → Tipo de Dados → **Número Decimal Fixo** (equivale a `double precision`)
- Isso garante precisão em cálculos de folha de pagamento

---

## 3. Verificar e tratar nulos

### Nulos em Super_ssn (employee)
```
Os employees com Super_ssn = NULL são gerentes-raiz (topo da hierarquia).
Verificado via Q2: apenas James Borg (888665555) não possui gerente.
NÃO remover esses registros — são os CEOs/diretores da empresa.
```

### Ação no Power Query:
- Selecionar coluna `Super_ssn`
- Transformar → Substituir Valores → `null` por `"Sem Gerente"`
- Manter os registros (não remover)

### Nulos em Works_on.Hours
```
James Borg tem Hours = NULL no projeto 20 (Reorganization).
Substituir por 0 ou pela média do projeto.
```
- Selecionar coluna `Hours` em works_on
- Substituir Valores: `null` → `0`

---

## 4. Verificar departamentos sem gerente

Query executada (Q3): nenhum departamento sem gerente encontrado no dataset padrão.

Se houvesse, o procedimento seria:
1. Identificar o Dnumber sem Mgr_ssn válido
2. Atribuir manualmente um employee como gerente com base em critérios de negócio
3. Atualizar via `UPDATE department SET Mgr_ssn = 'SSN_DO_GERENTE' WHERE Dnumber = X`

---

## 5. Verificar horas dos projetos

Query Q4 retorna o total de horas por projeto. Verificar:
- Projetos com 0 horas ou NULL devem ser investigados
- `works_on.Hours = NULL` para Borg no projeto 20 → substituído por 0

---

## 6. Separar colunas complexas

### Address (employee)
A coluna `Address` contém "Rua, Cidade, Estado" concatenados.

No Power Query:
- Selecionar coluna `Address`
- Transformar → **Dividir Coluna → Por Delimitador** → vírgula
- Renomear as três colunas resultantes: `Street`, `City`, `State`

---

## 7. Mesclar employee + department

Objetivo: adicionar o nome do departamento na tabela employee.

**Por que Mesclar e não Acrescentar?**
- **Mesclar (Merge)** = JOIN — combina colunas de duas tabelas com base em uma chave comum. Usado quando queremos *enriquecer* uma linha com dados de outra tabela.
- **Acrescentar (Append)** = UNION — empilha linhas de tabelas com a mesma estrutura. Não serve aqui porque as tabelas têm estruturas diferentes.

**Neste caso usamos Mesclar** porque queremos adicionar a coluna `Dname` da tabela `department` a cada linha de `employee`, usando `Dno = Dnumber` como chave. O Acrescentar apenas empilharia as linhas — não faria o relacionamento correto.

### Passos no Power Query:
1. Abrir a tabela `employee`
2. Página Inicial → **Mesclar Consultas**
3. Selecionar `department` como segunda tabela
4. Chave: `employee.Dno` = `department.Dnumber`
5. Tipo de junção: **Junção Externa Esquerda** (mantém todos os employees)
6. Expandir a coluna mesclada, selecionar apenas `Dname`
7. Renomear para `Department_Name`
8. Excluir a coluna original `Dno`

---

## 8. Junção employee + gerente (nomes dos gerentes)

**Via SQL (recomendado — Query Q1):**
```sql
SELECT 
    e.Fname, e.Minit, e.Lname,
    e.Ssn, e.Bdate, e.Address, e.Sex, e.Salary,
    e.Dno,
    CONCAT(m.Fname, ' ', m.Lname) AS Manager_name
FROM employee e
LEFT JOIN employee m ON e.Super_ssn = m.Ssn;
```

**Ou via Power Query (auto-relacionamento):**
1. Duplicar a tabela `employee` → renomear para `managers`
2. Manter apenas as colunas `Ssn`, `Fname`, `Lname` em `managers`
3. Na tabela `employee`: Mesclar com `managers`
4. Chave: `employee.Super_ssn` = `managers.Ssn`
5. Tipo: Junção Externa Esquerda
6. Expandir → selecionar `Fname` e `Lname` do gerente
7. Mesclar as duas colunas do gerente em `Manager_Name`

---

## 9. Mesclar Nome e Sobrenome

Na tabela `employee`:
1. Selecionar colunas `Fname` e `Lname` (Ctrl+clique)
2. Transformar → **Mesclar Colunas**
3. Separador: Espaço
4. Nome da coluna resultante: `Full_Name`
5. Excluir as colunas originais `Fname`, `Minit`, `Lname`

---

## 10. Mesclar Departamento + Localização

Objetivo: criar combinação única `Departamento - Localização` para o modelo estrela.

1. Abrir tabela `dept_locations`
2. Mesclar com `department` usando `Dnumber`
3. Expandir coluna `Dname`
4. Selecionar colunas `Dname` e `Dlocation`
5. Transformar → **Mesclar Colunas** → separador ` - `
6. Resultado: `Research - Houston`, `Administration - Stafford`, etc.

**Por que Mesclar e não Acrescentar aqui também?**
- Acrescentar empilharia linhas de department e dept_locations (estruturas incompatíveis).
- Mesclar faz o JOIN pelo Dnumber, permitindo combinar o nome do departamento com cada localização em uma única linha, criando combinações únicas que serão a chave da dimensão no modelo estrela.

---

## 11. Colaboradores por gerente

No Power Query, após ter a coluna `Manager_Name`:
1. Selecionar a tabela `employee` transformada
2. Página Inicial → **Agrupar Por**
3. Agrupar por: `Manager_Name`
4. Nova coluna: `Total_Colaboradores` → Operação: **Contagem de Linhas**

Resultado: tabela resumida com gerente → número de subordinados diretos.

---

## 12. Eliminar colunas desnecessárias

| Tabela | Colunas a eliminar |
|---|---|
| employee | `Ssn`, `Minit`, `Super_ssn`, `Dno` (após mescla) |
| department | `Mgr_ssn`, `Mgr_start_date`, `Dnumber` (após mescla) |
| works_on | — (todas necessárias) |
| project | `Dnum` (após relacionamento criado) |
| dependent | `Essn` (após mescla com employee) |
