solc --ast-compact-json  contracts/cobrand_agreement/EdietsComInc/gpt-4o_generated_code.sol > gpt-4o_ast.json

solc --ast-json  contracts/cobrand_agreement/EdietsComInc/gpt-4o_generated_code.sol > gpt-4o_ast.json

solc --ast-compact-json  ./gpt-4o_generated_code.sol > gpt-4o_ast.json

solc --ast-compact-json  ./gpt-4o_generated_code_revised.sol > gpt-4o_ast.json


solc --ast-compact-json  ./llama3_generated_code.sol > llama3_ast.json

solc --ast-compact-json  ./llama3_generated_code_revised.sol > llama3_ast.json

solc --ast-compact-json  ./gemini-1.5-pro_generated_code.sol > gemini_ast.json

solc --ast-compact-json  ./gemini-1.5-pro_generated_code_revised.sol >  gemini_ast.json
