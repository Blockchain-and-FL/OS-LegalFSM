
### Command
- batch mode for all contracts
```bash
python models/main.py --batch --models gpt-4o gemini-1.5-pro
```
- generate code for specific contract 
```bash
python models/main.py --contract EdietsComInc --contract_type cobrand_agreement --models gpt-4o
```
- generate code for all contracts under specific contract types 
```bash
python models/main.py --batch --models gpt-4o --contract_type cobrand_agreement
```

