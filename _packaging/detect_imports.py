#!/usr/bin/env python3
"""인간클로드 - Import Dependency Detector"""
import ast
import sys
import os
from pathlib import Path

# Get stdlib module names
STDLIB_MODULES = set(sys.stdlib_module_names) if hasattr(sys, 'stdlib_module_names') else set()
# Add common ones that might be missed
STDLIB_MODULES.update({'os', 'sys', 'json', 'csv', 're', 'math', 'datetime', 'pathlib',
                        'collections', 'itertools', 'functools', 'typing', 'dataclasses',
                        'argparse', 'logging', 'unittest', 'io', 'time', 'random',
                        'hashlib', 'base64', 'urllib', 'http', 'email', 'html',
                        'xml', 'sqlite3', 'tkinter', 'threading', 'multiprocessing',
                        'subprocess', 'shutil', 'tempfile', 'glob', 'fnmatch',
                        'zipfile', 'tarfile', 'gzip', 'bz2', 'lzma', 'configparser',
                        'struct', 'codecs', 'unicodedata', 'textwrap', 'string',
                        'difflib', 'pprint', 'copy', 'enum', 'abc', 'contextlib',
                        'decimal', 'fractions', 'statistics', 'operator', 'pickle',
                        'shelve', 'dbm', 'socket', 'ssl', 'select', 'selectors',
                        'signal', 'mmap', 'ctypes', 'concurrent', 'asyncio',
                        'webbrowser', 'cgi', 'cgitb', 'wsgiref', 'xmlrpc',
                        'compileall', 'py_compile', 'pdb', 'profile', 'timeit',
                        'trace', 'traceback', 'warnings', 'inspect', 'dis',
                        'importlib', 'pkgutil', 'token', 'keyword', 'linecache',
                        'tracemalloc', 'gc', 'weakref', 'array', 'queue', 'heapq',
                        'bisect', 'sched', 'calendar', 'locale', 'gettext',
                        'platform', 'errno', 'stat', 'fileinput', 'filecmp',
                        '_thread', 'builtins', 'abc', 'atexit', 'cmath', 'numbers',
                        'pprint', 'reprlib', 'types', 'typing_extensions'})

# Known package name mappings (import name -> pip package name)
PACKAGE_MAPPINGS = {
    'bs4': 'beautifulsoup4',
    'cv2': 'opencv-python',
    'PIL': 'Pillow',
    'sklearn': 'scikit-learn',
    'yaml': 'PyYAML',
    'dotenv': 'python-dotenv',
    'win10toast': 'win10toast',
    'docx': 'python-docx',
    'pptx': 'python-pptx',
    'xlrd': 'xlrd',
    'attr': 'attrs',
    'dateutil': 'python-dateutil',
    'wx': 'wxPython',
    'gi': 'PyGObject',
    'gtk': 'PyGObject',
    'pyside2': 'PySide2',
    'pyside6': 'PySide6',
    'PyQt5': 'PyQt5',
    'PyQt6': 'PyQt6',
    'usb': 'pyusb',
    'serial': 'pyserial',
    'paramiko': 'paramiko',
    'boto3': 'boto3',
    'botocore': 'botocore',
    'cryptography': 'cryptography',
    'Crypto': 'pycryptodome',
    'jwt': 'PyJWT',
    'lxml': 'lxml',
    'aiohttp': 'aiohttp',
    'aiofiles': 'aiofiles',
    'fastapi': 'fastapi',
    'uvicorn': 'uvicorn',
    'flask': 'flask',
    'django': 'Django',
    'sqlalchemy': 'SQLAlchemy',
    'alembic': 'alembic',
    'pymysql': 'PyMySQL',
    'psycopg2': 'psycopg2-binary',
    'redis': 'redis',
    'celery': 'celery',
    'pydantic': 'pydantic',
    'httpx': 'httpx',
    'requests': 'requests',
    'tqdm': 'tqdm',
    'click': 'click',
    'rich': 'rich',
    'colorama': 'colorama',
    'numpy': 'numpy',
    'pandas': 'pandas',
    'matplotlib': 'matplotlib',
    'scipy': 'scipy',
    'torch': 'torch',
    'tensorflow': 'tensorflow',
    'keras': 'keras',
    'transformers': 'transformers',
    'openai': 'openai',
    'anthropic': 'anthropic',
    'selenium': 'selenium',
    'playwright': 'playwright',
    'pytest': 'pytest',
    'freezegun': 'freezegun',
    'mock': 'mock',
    'win32api': 'pywin32',
    'win32con': 'pywin32',
    'win32gui': 'pywin32',
    'pywintypes': 'pywin32',
    'pythoncom': 'pywin32',
    'winerror': 'pywin32',
}


def extract_imports_from_file(filepath):
    """
    Parse a .py file with AST and extract all top-level import names.
    Returns a set of root module names (e.g. 'os.path' -> 'os').
    Returns empty set on parse error.
    """
    try:
        source = Path(filepath).read_text(encoding='utf-8', errors='replace')
        tree = ast.parse(source, filename=str(filepath))
    except SyntaxError as e:
        print(f"  [경고] 구문 오류 - {filepath}: {e}", file=sys.stderr)
        return set()
    except Exception as e:
        print(f"  [경고] 파일 읽기 실패 - {filepath}: {e}", file=sys.stderr)
        return set()

    imports = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                # 'import os.path' -> root is 'os'
                root = alias.name.split('.')[0]
                imports.add(root)
        elif isinstance(node, ast.ImportFrom):
            if node.module and node.level == 0:
                # 'from os.path import join' -> root is 'os'
                root = node.module.split('.')[0]
                imports.add(root)
            # relative imports (node.level > 0) are always local, skip
    return imports


def scan_imports(directory):
    """
    Scan all .py files under directory and return a sorted list of
    third-party root module names (stdlib excluded).
    """
    directory = Path(directory)
    if not directory.is_dir():
        print(f"[오류] 디렉터리를 찾을 수 없습니다: {directory}", file=sys.stderr)
        sys.exit(1)

    all_imports = set()
    py_files = list(directory.rglob('*.py'))

    if not py_files:
        print(f"  [경고] .py 파일이 없습니다: {directory}", file=sys.stderr)
        return []

    print(f"  스캔 중... {len(py_files)}개 .py 파일")
    for pyfile in py_files:
        found = extract_imports_from_file(pyfile)
        all_imports.update(found)

    # Filter out stdlib modules
    third_party = sorted(
        m for m in all_imports
        if m not in STDLIB_MODULES and not m.startswith('_')
    )
    return third_party


def read_requirements(req_file):
    """
    Parse requirements.txt and return a set of normalized package names.
    Handles comments, blank lines, version specifiers, and extras.
    """
    req_path = Path(req_file)
    if not req_path.is_file():
        return None  # File doesn't exist - signal to caller

    packages = set()
    for line in req_path.read_text(encoding='utf-8').splitlines():
        line = line.strip()
        if not line or line.startswith('#') or line.startswith('-'):
            continue
        # Strip extras: 'package[extra]>=1.0' -> 'package'
        # Strip version specifiers
        name = line.split('[')[0].split('>=')[0].split('<=')[0] \
                    .split('==')[0].split('!=')[0].split('>')[0] \
                    .split('<')[0].split('~=')[0].strip()
        if name:
            packages.add(name.lower())
    return packages


def resolve_pip_name(import_name):
    """Resolve an import name to its pip package name."""
    return PACKAGE_MAPPINGS.get(import_name, import_name)


def main():
    """
    Usage: detect_imports.py <source_dir> [requirements.txt]

    Scans source_dir for third-party imports, compares with requirements.txt,
    and prints warnings for undeclared or unused packages.
    """
    if len(sys.argv) < 2:
        print("사용법: detect_imports.py <소스_디렉터리> [requirements.txt]")
        print("예시:   detect_imports.py ../projects/project-001/src ../projects/project-001/requirements.txt")
        sys.exit(1)

    source_dir = sys.argv[1]
    req_file = sys.argv[2] if len(sys.argv) >= 3 else None

    print(f"\n[의존성 분석] {source_dir}")
    print("-" * 50)

    # Step 1: Scan imports from source
    found_imports = scan_imports(source_dir)

    if not found_imports:
        print("  서드파티 임포트 없음 (또는 모두 표준 라이브러리)")
    else:
        print(f"\n  발견된 서드파티 임포트 ({len(found_imports)}개):")
        for imp in found_imports:
            pip_name = resolve_pip_name(imp)
            if pip_name != imp:
                print(f"    - {imp}  (pip: {pip_name})")
            else:
                print(f"    - {imp}")

    # Step 2: Cross-reference with requirements.txt if provided
    req_packages = None
    if req_file:
        req_packages = read_requirements(req_file)
        if req_packages is None:
            print(f"\n  [경고] requirements.txt 없음: {req_file}")
        else:
            print(f"\n  requirements.txt 패키지 ({len(req_packages)}개):")
            for pkg in sorted(req_packages):
                print(f"    - {pkg}")

            # Find imports not in requirements.txt
            missing_from_req = []
            for imp in found_imports:
                pip_name = resolve_pip_name(imp).lower()
                if pip_name not in req_packages and imp.lower() not in req_packages:
                    missing_from_req.append(imp)

            if missing_from_req:
                print(f"\n  [경고] requirements.txt에 없는 임포트 ({len(missing_from_req)}개):")
                for imp in missing_from_req:
                    pip_name = resolve_pip_name(imp)
                    print(f"    ⚠ {imp}  (pip install {pip_name})")
            else:
                print("\n  [OK] 모든 임포트가 requirements.txt에 선언됨")

    # Step 3: Output final required packages list
    print("\n" + "=" * 50)
    print("필요한 패키지 목록 (pip install용):")
    if found_imports:
        for imp in found_imports:
            print(f"  {resolve_pip_name(imp)}")
    else:
        print("  (없음)")
    print("=" * 50 + "\n")

    # Return non-zero exit if there are undeclared imports
    if req_packages is not None and req_file:
        missing_from_req = []
        for imp in found_imports:
            pip_name = resolve_pip_name(imp).lower()
            if pip_name not in req_packages and imp.lower() not in req_packages:
                missing_from_req.append(imp)
        if missing_from_req:
            sys.exit(2)  # Warnings exist but non-fatal for packaging


if __name__ == '__main__':
    main()
