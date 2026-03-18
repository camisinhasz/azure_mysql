# Integração MySQL Azure + Power BI — azure_company

Projeto desenvolvido como desafio da DIO (Formação Power BI Analyst), cobrindo a criação de uma instância MySQL no Azure, importação do banco `azure_company` e transformação dos dados no Power BI via Power Query.

---

## Estrutura do repositório

```
├── company_db.sql                  # Script completo: schema + dados + queries auxiliares
├── transformacoes_power_query.md   # Guia detalhado de todas as transformações Power Query
└── README.md
```

---

## Etapas do projeto

### 1. Instância MySQL no Azure
- Criar recurso **Azure Database for MySQL** no portal Azure
- Configurar tier: **Burstable B1ms** (suficiente para o desafio)
- Adicionar regra de firewall para o IP local (ou 0.0.0.0/0 para testes)
- Anotar: servidor, usuário e senha para conexão

### 2. Criar o banco via Cloud Shell ou Workbench
```bash
# Cloud Shell
mysql -h <servidor>.mysql.database.azure.com -u <usuario> -p < company_db.sql
```
Ou no MySQL Workbench: abrir `company_db.sql` e executar.

### 3. Conectar Power BI ao MySQL Azure
- Obter dados → MySQL
- Servidor: `<nome>.mysql.database.azure.com`
- Banco: `azure_company`
- Credenciais: usuário e senha configurados no Azure

---

## Diagrama do banco

```
employee ──────────────── works_on ──── project
    │  └─ (Super_ssn) ──► employee       │
    │                                    └─── department
    └── Dno ──────────► department ──── dept_locations
                              │
employee ◄──────────── dependent
```

---

## Principais transformações realizadas

| # | Transformação | Método |
|---|---|---|
| 1 | Verificar tipos de dados e cabeçalhos | Power Query |
| 2 | Salary → Número Decimal Fixo (double) | Power Query |
| 3 | Super_ssn nulo → gerentes-raiz (manter) | Power Query |
| 4 | Hours nulo → substituir por 0 | Power Query |
| 5 | Separar coluna Address em Street/City/State | Power Query |
| 6 | Mesclar employee + department (Dname) | Power Query — Merge |
| 7 | Junção employee + gerente (Manager_Name) | SQL (Q1) + Power Query |
| 8 | Mesclar Fname + Lname → Full_Name | Power Query |
| 9 | Mesclar Dname + Dlocation → Dept_Local | Power Query — Merge |
| 10 | Agrupar por gerente (contagem de subordinados) | Power Query — Group By |
| 11 | Eliminar colunas desnecessárias | Power Query |

---

## Por que Mesclar e não Acrescentar?

**Mesclar (Merge Join)** combina colunas de tabelas diferentes usando uma chave comum — equivale ao JOIN do SQL. Usado nas transformações 6, 7 e 9 porque queremos *enriquecer* as linhas de uma tabela com dados de outra.

**Acrescentar (Append Union)** empilha linhas de tabelas com estrutura idêntica — equivale ao UNION do SQL. Não se aplica aqui porque `employee` e `department` têm estruturas completamente diferentes; empilhá-las não faria sentido semântico.

A combinação `Departamento - Localização` (transformação 9) precisa especificamente do Merge porque cada linha de `dept_locations` precisa ser enriquecida com o `Dname` vindo de `department` antes de concatenar as duas colunas. O Append apenas criaria mais linhas sem relacionar os dados.

---

## Query SQL utilizada para nomes dos gerentes

```sql
SELECT 
    e.Fname, e.Minit, e.Lname,
    e.Ssn, e.Bdate, e.Address, e.Sex, e.Salary,
    e.Dno,
    CONCAT(m.Fname, ' ', m.Lname) AS Manager_name
FROM employee e
LEFT JOIN employee m ON e.Super_ssn = m.Ssn;
```

Esta query usa um **auto-relacionamento** (self-join) na tabela `employee`, relacionando cada colaborador com seu gerente via `Super_ssn = Ssn`.

---

## Resultado das queries auxiliares

**Employees sem gerente (gerentes-raiz):**
| Ssn | Nome | Super_ssn |
|---|---|---|
| 888665555 | James Borg | NULL |

**Departamentos sem gerente:** nenhum encontrado.

**Colaboradores por gerente:**
| Gerente | Total |
|---|---|
| Franklin Wong | 3 |
| Jennifer Wallace | 2 |
| James Borg | 2 |

---

## Tecnologias

- Azure Database for MySQL
- MySQL Workbench
- Power BI Desktop (Power Query / M)
- SQL (DDL, DML, self-join)
