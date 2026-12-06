import requests
import sys
import os

COOKIE = '53616c7465645f5f43d7b558c35b403313f368651aa2f1b3f648bad8d1266dc3c2dc6493ac43b79ac0ab2fea8585b4bfa3d9bdc9b0c0714051e2c3ad41f9b8bd'
cookies = {
    "session": COOKIE
}

day = int(sys.argv[1])
url = f'https://adventofcode.com/2026/day/{day}/input'
response = requests.get(url, cookies=cookies)

filepath = f'./{day}/input'
with open(filepath, "w", encoding="utf-8") as f:
    f.write(response.text)

print(f"Saved to {filepath}")