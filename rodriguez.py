from flask import Flask, app, render_template, request, redirect, url_for, flash
from flask_mysqldb import MySQL
from flask_login import LoginManager, login_user, login_required, current_user, logout_user
from config import config
from werkzeug.security import generate_password_hash
from werkzeug.utils import secure_filename
from flask_mail import Mail, Message
from flask_weasyprint import HTML, Response, render_pdf
from datetime import datetime
import os
from models.entities.User import User
from models.ModelUser import ModelUser


rodriguezAPP = Flask(__name__)
rodriguezAPP.config.from_object(config['development'])
db      = MySQL(rodriguezAPP)
mail    = Mail(rodriguezAPP)
adminUsuarios = LoginManager (rodriguezAPP)

EXTENSIONES_IMG = {'jpg', 'jpeg', 'png', 'webp', 'gif'}

def guardarImagen(archivo):
    """Guarda la imagen en static/img y regresa su nombre (None si no se subió nada válido)."""
    if archivo is None or archivo.filename == '':
        return None
    nombre = secure_filename(archivo.filename)
    if '.' not in nombre or nombre.rsplit('.', 1)[1].lower() not in EXTENSIONES_IMG:
        return None
    archivo.save(os.path.join(rodriguezAPP.root_path, 'static', 'img', nombre))
    return nombre

@adminUsuarios.user_loader
def agregarUsuario(id):
    return ModelUser.get_by_id(db,id) 

@rodriguezAPP.route('/')
def home():
    return render_template('home.html')

@rodriguezAPP.route('/signup', methods=['GET', 'POST'])
def signup():
    if request.method == 'POST':
        nombre = request.form['nombre']
        correo = request.form['correo']
        clave  = request.form['clave']
        claveCifrada = generate_password_hash(clave)
        regUsuario = db.connection.cursor()
        regUsuario.execute("INSERT INTO usuario (nombre,correo,clave) VALUES (%s, %s, %s)", (nombre,correo,claveCifrada))
        db.connection.commit()
        regUsuario.close()
        try:
            bienvenida = Message("Bienvenido a Pepito's Store", recipients=[correo])
            bienvenida.body = (f"¡Hola, {nombre}!\n\n"
                               "Bienvenido a Pepito's Store.\n"
                               "Tu cuenta ha sido registrada exitosamente y ya puedes iniciar sesión.\n\n"
                               "¡Gracias por formar parte de nuestra comunidad!\n\n"
                               "Atentamente,\nEquipo Pepito's Store")
            mail.send(bienvenida)
            flash("Usuario registrado. Correo de bienvenida enviado.")
        except Exception as ex:
            print('No se pudo enviar el correo:', ex)
            flash("Usuario registrado, pero no se pudo enviar el correo.")
        return redirect(url_for('home'))
    return redirect(url_for('home'))

@rodriguezAPP.route('/signin', methods = ['GET', 'POST'])
def signin():
    if request.method == 'POST':
        usuario = User(0,None,request.form['correo'], request.form['clave'],None)
        usuarioAutenticado = ModelUser.signin(db,usuario)
        if usuarioAutenticado is not None:
            if usuarioAutenticado.clave:
                login_user(usuarioAutenticado)
                if usuarioAutenticado.perfil == 'A':
                    return redirect (url_for('home_admin'))
                else:
                    return redirect (url_for('home_user'))
            else:
                flash('contraseña incorrecta')
                return redirect(url_for('home'))
        else:
            flash('Usuario inexistente')
            return redirect(url_for('home'))
    else:
        return render_template('home.html')

@rodriguezAPP.route('/signout', methods = ['GET', 'POST'])
def signout():
    logout_user()
    return redirect(url_for('home'))

@rodriguezAPP.route('/home_admin', methods = ['GET', 'POST'])
@login_required
def home_admin():
    return render_template ('home_admin.html')

@rodriguezAPP.route('/home_user', methods=['GET', 'POST'])
@login_required
def home_user():
    selProducto = db.connection.cursor()
    selProducto.execute("SELECT id_producto, nombre, descripcion, precio, stock, imagen, id_categoria FROM producto WHERE stock > 0")
    productos = selProducto.fetchall()
    selProducto.close()
    return render_template(
        'home_user.html',
        productos=productos
    )

@rodriguezAPP.route('/sUsuario', methods = ['GET', 'POST'])
@login_required
def sUsuario():
    if current_user.perfil == 'A':
        selUsuario = db.connection.cursor()
        selUsuario.execute("SELECT * FROM usuario")
        U = selUsuario.fetchall()
        selUsuario.close()
        return render_template ('users.html', usuarios = U)
    else:
        return render_template('home.html')

@rodriguezAPP.route('/uUsuario/<int:id>', methods = ['GET', 'POST'])
@login_required
def uUsuario(id):
    if current_user.perfil == 'A':
        nombre = request.form ['nombre']
        correo = request.form ['correo']
        perfil = request.form ['perfil']
        actUsuario = db.connection.cursor()
        actUsuario.execute("UPDATE usuario SET nombre = %s, correo = %s, perfil = %s WHERE id = %s", (nombre,correo,perfil,id))
        db.connection.commit()
        actUsuario.close()
        flash ('Registro Actualizado')
        return redirect(url_for('sUsuario'))
    else:
        return render_template('home.html')

@rodriguezAPP.route('/iUsuario', methods = ['GET', 'POST'])
@login_required
def iUsuario():
    if current_user.perfil == 'A':
        nombre = request.form ['nombre']
        correo = request.form ['correo']
        perfil = request.form ['perfil']
        clave  = request.form ['clave']
        claveCifrada = generate_password_hash(clave)
        regUsuario = db.connection.cursor()
        regUsuario.execute("INSERT INTO usuario (nombre,correo,clave,perfil) VALUES (%s,%s,%s,%s)",(nombre,correo,claveCifrada,perfil))
        db.connection.commit()
        flash ("Usuario registrado Satisfactoriamente")
        regUsuario.close()
        return redirect(url_for('sUsuario'))
    else:
        return render_template('home.html')

    
@rodriguezAPP.route('/dUsuario/<int:id>', methods = ['GET', 'POST'])
@login_required
def dUsuario(id):
    if current_user.perfil == 'A':
        delUsuario = db.connection.cursor()
        delUsuario.execute("DELETE FROM usuario WHERE id = %s", (id,))
        db.connection.commit()
        delUsuario.close()
        flash("Usuario eliminado")
        return redirect(url_for('sUsuario'))
    else:
        return render_template('home.html')

@rodriguezAPP.route('/sProducto', methods = ['GET','POST'])
@login_required
def sProducto():
    if current_user.perfil == 'A':
        selProducto = db.connection.cursor()
        selProducto.execute("SELECT id_producto, nombre, descripcion, precio, stock, imagen, id_categoria FROM producto")
        p = selProducto.fetchall()
        selProducto.execute("SELECT id_categoria, nombre FROM categoria")
        c = selProducto.fetchall()
        selProducto.close()
        return render_template('productos.html', productos = p, categorias = c)
    else:
        return render_template("home.html")

@rodriguezAPP.route('/iProducto', methods = ['GET','POST'])
@login_required
def iProducto():
    if current_user.perfil == 'A':
        nombre       = request.form['nombre']
        descripcion  = request.form['descripcion']
        precio       = request.form['precio']
        stock        = request.form['stock']
        id_categoria = request.form['id_categoria']
        imagen       = guardarImagen(request.files.get('imagen'))
        regProducto = db.connection.cursor()
        regProducto.execute("INSERT INTO producto (nombre,descripcion,precio,stock,imagen,id_categoria) VALUES (%s,%s,%s,%s,%s,%s)",(nombre,descripcion,precio,stock,imagen,id_categoria))
        db.connection.commit()
        regProducto.close()
        flash("Producto registrado Satisfactoriamente")
        return redirect(url_for('sProducto'))
    else:
        return render_template("home.html")

@rodriguezAPP.route('/uProducto/<int:id>', methods = ['GET','POST'])
@login_required
def uProducto(id):
    if current_user.perfil == 'A':
        nombre       = request.form['nombre']
        descripcion  = request.form['descripcion']
        precio       = request.form['precio']
        stock        = request.form['stock']
        id_categoria = request.form['id_categoria']
        imagen       = guardarImagen(request.files.get('imagen'))
        actProducto = db.connection.cursor()
        actProducto.execute("UPDATE producto SET nombre = %s, descripcion = %s, precio = %s, stock = %s, id_categoria = %s, imagen = COALESCE(%s, imagen) WHERE id_producto = %s",(nombre,descripcion,precio,stock,id_categoria,imagen,id))
        db.connection.commit()
        actProducto.close()
        flash("Producto Actualizado")
        return redirect(url_for('sProducto'))
    else:
        return render_template("home.html")

@rodriguezAPP.route('/dProducto/<int:id>', methods = ['GET','POST'])
@login_required
def dProducto(id):
    if current_user.perfil == 'A':
        try:
            delProducto = db.connection.cursor()
            delProducto.execute("DELETE FROM producto WHERE id_producto = %s", (id,))
            db.connection.commit()
            delProducto.close()
            flash("Producto eliminado")
        except Exception as ex:
            db.connection.rollback()
            print('No se pudo eliminar el producto:', ex)
            flash("No se puede eliminar: el producto ya forma parte de un pedido")
        return redirect(url_for('sProducto'))
    else:
        return render_template("home.html")

@rodriguezAPP.route('/reporteProducto', methods = ['GET'])
@login_required
def reporteProducto():
    if current_user.perfil == 'A':
        categoria   = request.args.get('id_categoria', '')
        existencias = request.args.get('existencias', '')
        if categoria and not categoria.isdigit():
            categoria = ''
        if existencias not in ('', 'disponible', 'agotado'):
            existencias = ''
        repProducto = db.connection.cursor()
        repProducto.execute("SELECT p.id_producto, p.nombre, p.descripcion, p.precio, p.stock, c.nombre FROM producto p LEFT JOIN categoria c ON c.id_categoria = p.id_categoria WHERE (%s = '' OR p.id_categoria = %s) AND (%s = '' OR (%s = 'disponible' AND p.stock > 0) OR (%s = 'agotado' AND p.stock = 0)) ORDER BY p.id_producto",(categoria,categoria,existencias,existencias,existencias))
        p = repProducto.fetchall()
        valor_inventario = sum(float(fila[3] or 0) * int(fila[4] or 0) for fila in p)
        nombreCategoria = ''
        if categoria:
            repProducto.execute("SELECT nombre FROM categoria WHERE id_categoria = %s", (categoria,))
            fila = repProducto.fetchone()
            nombreCategoria = fila[0] if fila else ''
        repProducto.close()
        html = render_template('reporte_productos.html', productos = p, categoria = nombreCategoria, existencias = existencias, fecha = datetime.now(), valor_inventario = valor_inventario)
        return render_pdf(HTML(string = html), download_filename = 'reporte_productos.pdf', automatic_download = False)
    else:
        return render_template("home.html")



if __name__ == '__main__':
    rodriguezAPP.run(port=1500 )
