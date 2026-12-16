"""Local installer prototype: apply the known TransGen Final A PPF safely."""
import argparse, hashlib, shutil, struct, sys
from pathlib import Path
JP='f7e01d3697148b90a46a97143b177d2362dd48f932deef9856aa3f3ab4d95024'
EN='77ebbf45d9867beb20fd453836efb33048c7cf7580eae73a937f7687753b798d'
PATCH='c81d5aa831d9338d8ba17c3c7113458bb4824077c4e0b8b4a73c7ed35cb499e4'
def digest(path):
    with path.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def records(data):
    if hashlib.sha256(data).hexdigest()!=PATCH: raise ValueError('PPF no reconocido: solo TransGen Final A probado.')
    if data[:6]!=b'PPF30\x02' or data[56:60]!=bytes(4): raise ValueError('Cabecera PPF no compatible.')
    end=data.rfind(b'@BEGIN_FILE_ID.DIZ')
    if end<60 or not data.endswith(b'@END_FILE_ID.DIZ\x00\x0c'): raise ValueError('Pie PPF inesperado.')
    i=60; result=[]
    while i<end:
        if i+9>end: raise ValueError('Registro truncado.')
        offset,n=struct.unpack_from('<QB',data,i); i+=9
        if not n or i+n>end: raise ValueError('Longitud invalida.')
        result.append((offset,data[i:i+n])); i+=n
    return result
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ('iso','ppf','output'): parser.add_argument(name,type=Path)
    a=parser.parse_args(); src,patch,out=(p.resolve() for p in (a.iso,a.ppf,a.output))
    if out.exists() or out in (src,patch): raise ValueError('La salida ya existe o coincide con una entrada. No se sobrescribe.')
    print('Verificando ISO japonesa...',flush=True)
    h=digest(src); print('SHA256 original:',h)
    if h!=JP: raise ValueError('ISO japonesa no reconocida; no se aplicara el parche.')
    rec=records(patch.read_bytes()); size=src.stat().st_size
    if any(o+len(b)>size for o,b in rec): raise ValueError('Parche fuera de los limites de la ISO.')
    if shutil.disk_usage(out.parent).free<size: raise ValueError('Espacio insuficiente.')
    print('Copiando ISO y aplicando',len(rec),'registros...',flush=True)
    created=False
    try:
        with out.open('xb') as f:
            created=True
            with src.open('rb') as original: shutil.copyfileobj(original,f,8*1024*1024)
            for offset,block in rec: f.seek(offset); f.write(block)
        print('Verificando resultado...',flush=True)
        h=digest(out); print('SHA256 traducida:',h)
        print('COINCIDE con ISO inglesa conocida.' if h==EN else 'NO COINCIDE con ISO inglesa conocida. Conservar para diagnostico; no recompilar aun.')
    except BaseException:
        if created: out.unlink(missing_ok=True)
        raise
if __name__=='__main__':
    try: main()
    except (OSError,ValueError) as e: print('ERROR:',e,file=sys.stderr); sys.exit(1)
