# StudyFlow - Prova de Conceito

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.13.0-blue?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-2.19.0-blue?style=for-the-badge&logo=dart)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

Sistema inteligente de organização de estudos com gamificação e recomendações personalizadas

</div>

---

## 👥 Colaboradores
- MATHEUS GABRIEL CANUTO VAZ CANEDO
- FRANCISCO AUGUSTO MELO ROCHA
- KAYNAN CLINTON SILVA GUIMARAES
- SAMUEL GUSTAVO MARIGHETI
- DANIEL PAZ TELES DE ALMEIDA
- ALLAN PEREIRA GOMES DOS SANTOS
- VINICIUS SALES LIMA

---

## 📋 Índice
- [Visão Geral](#-visão-geral)
- [Funcionalidades](#-funcionalidades)
- [Tecnologias Utilizadas](#-tecnologias-utilizadas)
- [Arquitetura do Projeto](#-arquitetura-do-projeto)
- [Instalação e Execução](#-instalação-e-execução)
- [Colaboradores](#-colaboradores)

---

## 🎯 Visão Geral
O **StudyFlow** é uma prova de conceito (POC) desenvolvida em **Flutter** que visa resolver problemas comuns de organização estudantil através de um sistema inteligente com:

- Planejamento semanal de estudos  
- Sistema de tarefas e disciplinas  
- Timer Pomodoro integrado  
- Recomendações inteligentes baseadas no desempenho  
- Elementos de gamificação para engajamento  

---

## ✨ Funcionalidades

### Principais
- ✅ Cadastro de disciplinas  
- ✅ Gestão de tarefas (tarefas, provas e trabalhos)  
- ✅ Timer Pomodoro com persistência entre telas  
- ✅ Sistema de recomendações inteligentes  
- ✅ Estatísticas e gamificação para engajamento  
- ✅ Interface responsiva para mobile  

### Técnicas
- ✅ Persistência local com banco offline  
- ✅ Gerenciamento de estado com **Provider**  
- ✅ Arquitetura escalável e modular  
- ✅ Design system consistente  

---

## 🛠 Tecnologias Utilizadas
**Frontend**
- Flutter 3.13.0  
- Dart 2.19.0  
- Material Design  

**Gerenciamento de Estado**
- Provider 6.0.5  

**Persistência de Dados**
- Drift (Moor) 2.13.0  
- SQLite  
- Path Provider 2.1.1  

**UI/UX**
- Google Fonts 6.1.0  
- Percent Indicator 4.2.5  
- Cupertino Icons 1.0.8  

**Utilitários**
- Intl 0.20.2  

**Ferramentas de Desenvolvimento**
- Flutter Launcher Icons 0.14.4  
- Build Runner 2.4.0  
- Flutter Lints 3.0.0  

---

## 🏗 Arquitetura do Projeto
### Padrão Arquitetural
- **MVVM com Provider**  
- **Injeção de Dependência** via Provider pattern


### Fluxo de Dados
`UI → Provider → Services → Repository → Database (SQLite)`

---

## 🚀 Instalação e Execução
### Pré-requisitos
- Flutter SDK 3.13.0+  
- Dart 2.19.0+  
- Dispositivo ou emulador Android
