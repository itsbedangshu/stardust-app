import json
import sys

def extract(log_path, step_index):
    with open(log_path, 'r') as f:
        for line in f:
            try:
                data = json.loads(line)
                if data.get('step_index') == step_index + 1: # The response is usually index+1 or +2
                    if data.get('type') == 'TOOL_RESPONSE' or 'content' in data:
                        content = data.get('content', '')
                        if 'The following code has been modified' in content:
                            # Extract code between " format:\n" and "The above content"
                            parts = content.split(' format:\n')
                            if len(parts) > 1:
                                code_lines = parts[1].split('\nThe above content')[0].split('\n')
                                # Remove line number prefix "1: ", "2: ", etc.
                                clean_lines = []
                                for l in code_lines:
                                    if ': ' in l:
                                        clean_lines.append(l.split(': ', 1)[1])
                                    else:
                                        clean_lines.append(l)
                                return '\n'.join(clean_lines)
            except:
                continue
    return None

if __name__ == "__main__":
    # nominees_screen.dart in defb2962 was viewed at step 802
    res = extract('/Users/bedangshurajmudiar/.gemini/antigravity/brain/defb2962-4c9e-4861-8a67-31af35f68aca/.system_generated/logs/overview.txt', 802)
    if res:
        print(res)
