from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.text import WD_LINE_SPACING
from pathlib import Path


OUT = Path("Guia_de_presentacion_MegaBike.docx")

NAVY = "0B2545"
BLUE = "2E74B5"
DARK_BLUE = "1F4D78"
MUTED = "5B6573"
LIGHT_BLUE = "E8EEF5"
LIGHT_GRAY = "F2F4F7"
CALLOUT = "F4F6F9"
WHITE = "FFFFFF"
GOLD = "7A5A00"


def set_run_font(run, name="Calibri", size=None, color=None, bold=None, italic=None):
    run.font.name = name
    run._element.get_or_add_rPr().rFonts.set(qn("w:ascii"), name)
    run._element.get_or_add_rPr().rFonts.set(qn("w:hAnsi"), name)
    if size is not None:
        run.font.size = Pt(size)
    if color:
        run.font.color.rgb = RGBColor.from_string(color)
    if bold is not None:
        run.bold = bold
    if italic is not None:
        run.italic = italic


def set_cell_shading(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = tc_pr.find(qn("w:shd"))
    if shd is None:
        shd = OxmlElement("w:shd")
        tc_pr.append(shd)
    shd.set(qn("w:fill"), fill)


def set_cell_margins(cell, top=80, start=120, bottom=80, end=120):
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    tc_mar = tc_pr.first_child_found_in("w:tcMar")
    if tc_mar is None:
        tc_mar = OxmlElement("w:tcMar")
        tc_pr.append(tc_mar)
    for m, v in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = tc_mar.find(qn(f"w:{m}"))
        if node is None:
            node = OxmlElement(f"w:{m}")
            tc_mar.append(node)
        node.set(qn("w:w"), str(v))
        node.set(qn("w:type"), "dxa")


def set_cell_width(cell, width):
    tc_pr = cell._tc.get_or_add_tcPr()
    tc_w = tc_pr.find(qn("w:tcW"))
    if tc_w is None:
        tc_w = OxmlElement("w:tcW")
        tc_pr.append(tc_w)
    tc_w.set(qn("w:w"), str(width))
    tc_w.set(qn("w:type"), "dxa")


def set_table_geometry(table, widths, indent=120):
    table.alignment = WD_TABLE_ALIGNMENT.LEFT
    table.autofit = False
    tbl = table._tbl
    tbl_pr = tbl.tblPr
    tbl_w = tbl_pr.find(qn("w:tblW"))
    if tbl_w is None:
        tbl_w = OxmlElement("w:tblW")
        tbl_pr.append(tbl_w)
    tbl_w.set(qn("w:w"), str(sum(widths)))
    tbl_w.set(qn("w:type"), "dxa")
    tbl_ind = tbl_pr.find(qn("w:tblInd"))
    if tbl_ind is None:
        tbl_ind = OxmlElement("w:tblInd")
        tbl_pr.append(tbl_ind)
    tbl_ind.set(qn("w:w"), str(indent))
    tbl_ind.set(qn("w:type"), "dxa")
    grid = tbl.tblGrid
    for child in list(grid):
        grid.remove(child)
    for width in widths:
        col = OxmlElement("w:gridCol")
        col.set(qn("w:w"), str(width))
        grid.append(col)
    for row in table.rows:
        for idx, cell in enumerate(row.cells):
            set_cell_width(cell, widths[idx])
            set_cell_margins(cell)
            cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def set_repeat_table_header(row):
    tr_pr = row._tr.get_or_add_trPr()
    tbl_header = OxmlElement("w:tblHeader")
    tbl_header.set(qn("w:val"), "true")
    tr_pr.append(tbl_header)


def set_paragraph_border_bottom(paragraph, color="D7DBE2", size="8", space="1"):
    p = paragraph._p
    p_pr = p.get_or_add_pPr()
    borders = p_pr.find(qn("w:pBdr"))
    if borders is None:
        borders = OxmlElement("w:pBdr")
        p_pr.append(borders)
    bottom = OxmlElement("w:bottom")
    bottom.set(qn("w:val"), "single")
    bottom.set(qn("w:sz"), size)
    bottom.set(qn("w:space"), space)
    bottom.set(qn("w:color"), color)
    borders.append(bottom)


def add_page_field(paragraph):
    run = paragraph.add_run()
    fld_char1 = OxmlElement("w:fldChar")
    fld_char1.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = " PAGE "
    fld_char2 = OxmlElement("w:fldChar")
    fld_char2.set(qn("w:fldCharType"), "end")
    run._r.append(fld_char1)
    run._r.append(instr)
    run._r.append(fld_char2)
    set_run_font(run, size=9, color=MUTED)


def add_table(doc, headers, rows, widths, header_fill=LIGHT_BLUE, font_size=9.5):
    table = doc.add_table(rows=1, cols=len(headers))
    set_table_geometry(table, widths)
    hdr = table.rows[0]
    set_repeat_table_header(hdr)
    for i, text in enumerate(headers):
        cell = hdr.cells[i]
        set_cell_shading(cell, header_fill)
        p = cell.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(str(text))
        set_run_font(r, size=font_size, color=NAVY, bold=True)
    for row_data in rows:
        row = table.add_row()
        for i, value in enumerate(row_data):
            cell = row.cells[i]
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.line_spacing = 1.1
            r = p.add_run(str(value))
            set_run_font(r, size=font_size, color="263238")
    set_table_geometry(table, widths)
    doc.add_paragraph().paragraph_format.space_after = Pt(1)
    return table


def add_callout(doc, label, text, fill=CALLOUT, label_color=NAVY):
    table = doc.add_table(rows=1, cols=1)
    set_table_geometry(table, [9360])
    cell = table.cell(0, 0)
    set_cell_shading(cell, fill)
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.18
    r = p.add_run(label + "  ")
    set_run_font(r, size=10, color=label_color, bold=True)
    r = p.add_run(text)
    set_run_font(r, size=10, color="263238")
    doc.add_paragraph().paragraph_format.space_after = Pt(1)
    return table


def add_code(doc, text):
    table = doc.add_table(rows=1, cols=1)
    set_table_geometry(table, [9360])
    cell = table.cell(0, 0)
    set_cell_shading(cell, "F7F8FA")
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.05
    r = p.add_run(text)
    set_run_font(r, name="Consolas", size=8.4, color="263238")
    doc.add_paragraph().paragraph_format.space_after = Pt(1)


def add_bullets(doc, items):
    for item in items:
        p = doc.add_paragraph(style="List Bullet")
        p.paragraph_format.left_indent = Inches(0.375)
        p.paragraph_format.first_line_indent = Inches(-0.188)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.line_spacing = 1.25
        r = p.add_run(item)
        set_run_font(r, size=11, color="263238")


def add_numbers(doc, items):
    for item in items:
        p = doc.add_paragraph(style="List Number")
        p.paragraph_format.left_indent = Inches(0.375)
        p.paragraph_format.first_line_indent = Inches(-0.188)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.line_spacing = 1.25
        r = p.add_run(item)
        set_run_font(r, size=11, color="263238")


def add_para(doc, text, bold_prefix=None, color="263238", italic=False, after=6):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(after)
    p.paragraph_format.line_spacing = 1.25
    if bold_prefix and text.startswith(bold_prefix):
        r = p.add_run(bold_prefix)
        set_run_font(r, size=11, color=color, bold=True)
        r = p.add_run(text[len(bold_prefix):])
        set_run_font(r, size=11, color=color, italic=italic)
    else:
        r = p.add_run(text)
        set_run_font(r, size=11, color=color, italic=italic)
    return p


def add_heading(doc, text, level=1):
    p = doc.add_paragraph(style=f"Heading {level}")
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    if level == 1:
        set_run_font(r, size=16, color=BLUE, bold=True)
    elif level == 2:
        set_run_font(r, size=13, color=BLUE, bold=True)
    else:
        set_run_font(r, size=12, color=DARK_BLUE, bold=True)
    return p


def configure_styles(doc):
    styles = doc.styles
    normal = styles["Normal"]
    normal.font.name = "Calibri"
    normal._element.rPr.rFonts.set(qn("w:ascii"), "Calibri")
    normal._element.rPr.rFonts.set(qn("w:hAnsi"), "Calibri")
    normal.font.size = Pt(11)
    normal.font.color.rgb = RGBColor.from_string("263238")
    normal.paragraph_format.space_before = Pt(0)
    normal.paragraph_format.space_after = Pt(6)
    normal.paragraph_format.line_spacing = 1.25
    for name, size, color, before, after in [
        ("Heading 1", 16, BLUE, 18, 10),
        ("Heading 2", 13, BLUE, 14, 7),
        ("Heading 3", 12, DARK_BLUE, 10, 5),
    ]:
        s = styles[name]
        s.font.name = "Calibri"
        s._element.rPr.rFonts.set(qn("w:ascii"), "Calibri")
        s._element.rPr.rFonts.set(qn("w:hAnsi"), "Calibri")
        s.font.size = Pt(size)
        s.font.bold = True
        s.font.color.rgb = RGBColor.from_string(color)
        s.paragraph_format.space_before = Pt(before)
        s.paragraph_format.space_after = Pt(after)
        s.paragraph_format.line_spacing = 1.1
        s.paragraph_format.keep_with_next = True
    for name in ("List Bullet", "List Number"):
        s = styles[name]
        s.font.name = "Calibri"
        s._element.rPr.rFonts.set(qn("w:ascii"), "Calibri")
        s._element.rPr.rFonts.set(qn("w:hAnsi"), "Calibri")
        s.font.size = Pt(11)
        s.paragraph_format.left_indent = Inches(0.375)
        s.paragraph_format.first_line_indent = Inches(-0.188)
        s.paragraph_format.space_after = Pt(4)
        s.paragraph_format.line_spacing = 1.25


def configure_page(doc):
    section = doc.sections[0]
    section.page_width = Inches(8.5)
    section.page_height = Inches(11)
    section.top_margin = Inches(1)
    section.bottom_margin = Inches(1)
    section.left_margin = Inches(1)
    section.right_margin = Inches(1)
    section.header_distance = Inches(0.492)
    section.footer_distance = Inches(0.492)
    section.different_first_page_header_footer = False
    header = section.header
    hp = header.paragraphs[0]
    hp.alignment = WD_ALIGN_PARAGRAPH.LEFT
    hp.paragraph_format.space_after = Pt(4)
    r = hp.add_run("MEGABIKE  |  GUÍA DE PRESENTACIÓN")
    set_run_font(r, size=8.5, color=MUTED, bold=True)
    set_paragraph_border_bottom(hp)
    footer = section.footer
    fp = footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    fp.paragraph_format.space_before = Pt(4)
    r = fp.add_run("MegaBike  ·  Página ")
    set_run_font(r, size=8.5, color=MUTED)
    add_page_field(fp)


def cover(doc):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(0)
    for _ in range(7):
        doc.add_paragraph().paragraph_format.space_after = Pt(0)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(14)
    r = p.add_run("GUÍA DE PRESENTACIÓN")
    set_run_font(r, size=11, color=GOLD, bold=True)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(8)
    r = p.add_run("MegaBike")
    set_run_font(r, size=32, color=NAVY, bold=True)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(28)
    r = p.add_run("Cómo funciona la aplicación web y su lógica interna")
    set_run_font(r, size=15, color=DARK_BLUE)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(70)
    r = p.add_run("Catálogo, compras, turnos, administración, base de datos e integraciones")
    set_run_font(r, size=10.5, color=MUTED, italic=True)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(5)
    r = p.add_run("Documento de apoyo para la presentación del proyecto")
    set_run_font(r, size=10, color=NAVY, bold=True)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("Rails 7.1.6  ·  Ruby 3.4  ·  SQLite en desarrollo")
    set_run_font(r, size=9.5, color=MUTED)
    doc.add_page_break()


def build():
    doc = Document()
    configure_styles(doc)
    configure_page(doc)
    core = doc.core_properties
    core.title = "Guía de presentación y funcionamiento de MegaBike"
    core.subject = "Funcionamiento, lógica e integraciones de la aplicación MegaBike"
    core.author = "MegaBike"
    core.keywords = "MegaBike, Rails, e-commerce, turnos, Letter Opener, Cloudinary"
    cover(doc)

    add_heading(doc, "1. Propósito de la aplicación", 1)
    add_para(doc, "MegaBike es una aplicación web para una bicicletería que combina un catálogo de productos, un carrito de compras, solicitudes de turnos de servicio y un panel administrativo. La idea central es que una persona pueda conocer el negocio, consultar el catálogo y dejar una compra o solicitud de atención desde el mismo sitio.")
    add_para(doc, "La aplicación está pensada para funcionar en dos niveles. Del lado público ofrece una experiencia simple para visitantes y clientes. Del lado privado permite al administrador mantener el catálogo, administrar marcas y categorías, consultar las compras realizadas y recibir notificaciones de las operaciones importantes.")
    add_callout(doc, "Idea clave", "La compra no requiere una cuenta. Un visitante puede completar sus datos, confirmar el pedido y recibir la confirmación. El registro es opcional y sirve para conservar una identidad de cliente dentro de la aplicación.")

    add_heading(doc, "2. Roles y permisos", 1)
    add_table(doc, ["Rol", "Qué puede hacer"], [
        ("Visitante", "Navegar por las páginas, buscar productos, agregarlos al carrito, completar una compra como invitado y solicitar un turno."),
        ("Cliente registrado", "Todo lo anterior, además de iniciar sesión, recuperar su contraseña y realizar operaciones usando su cuenta."),
        ("Administrador", "Acceder al panel privado, administrar productos, marcas y categorías, consultar compras y ver el detalle de cada pedido."),
    ], [1900, 7460])
    add_para(doc, "La autorización se controla desde el controlador base. Las acciones administrativas pasan por una verificación de sesión y de rol, por lo que una persona que no es administradora no debería poder entrar a las rutas privadas aunque conozca la URL.")

    add_heading(doc, "3. Recorrido general de la página", 1)
    add_heading(doc, "3.1 Inicio y navegación pública", 2)
    add_para(doc, "La página de inicio presenta la identidad de MegaBike y dirige a las áreas principales: productos, servicios, información del negocio, preguntas frecuentes y contacto. La navegación se mantiene disponible desde el encabezado y el pie de página para que el visitante pueda cambiar de sección sin perder el contexto.")
    add_heading(doc, "3.2 Catálogo de productos", 2)
    add_para(doc, "En la sección de productos se muestran únicamente los registros activos. El visitante puede recorrer el catálogo, aplicar filtros o buscar por texto y abrir el detalle de un producto. Cada producto tiene nombre, descripción, precio, stock, marca, categoría e imagen opcional.")
    add_bullets(doc, [
        "El precio y el stock se leen desde la base de datos.",
        "La marca y la categoría se seleccionan desde registros normalizados, en lugar de escribirse libremente cada vez.",
        "Los productos sin stock no deberían poder agregarse al carrito.",
        "La imagen puede cargarse desde una URL o subirse directamente a Cloudinary desde el formulario administrativo.",
    ])
    add_heading(doc, "3.3 Carrito", 2)
    add_para(doc, "El carrito se mantiene en la sesión del navegador. Esto permite que un visitante agregue productos sin iniciar sesión. Cada línea del carrito conserva el identificador del producto y la cantidad. Al abrir el carrito, la aplicación vuelve a consultar los productos para mostrar nombre, precio y subtotal actualizados.")
    add_callout(doc, "Importante", "El carrito no es todavía una compra. La compra se crea recién cuando el visitante confirma el formulario de checkout y la aplicación puede validar los productos y el stock.")

    add_heading(doc, "4. Proceso de compra", 1)
    add_para(doc, "La compra representa una solicitud de pedido. En esta versión no hay una pasarela de pago online integrada: el sistema registra el pedido, descuenta stock y notifica al cliente y al administrador. El pago y la coordinación de entrega se resuelven por el canal comercial que defina el negocio.")
    add_numbers(doc, [
        "El visitante agrega uno o más productos al carrito.",
        "Desde el carrito ingresa al checkout y completa nombre, correo, teléfono y observaciones de entrega.",
        "El controlador de pedidos valida los datos, comprueba que los productos estén activos y verifica que haya stock suficiente.",
        "Dentro de una transacción se crea la orden, se crean sus ítems, se copia el precio de cada producto y se descuenta el stock.",
        "Se envían la notificación de nueva compra al administrador y la confirmación de compra al correo del cliente.",
        "La aplicación redirige a la pantalla de detalle con el mensaje: Compra realizada correctamente.",
    ])
    add_heading(doc, "4.1 Por qué se usan Order y OrderItem", 2)
    add_para(doc, "La tabla orders representa el encabezado de la compra: cliente, correo, teléfono, observaciones, fecha y total. La tabla order_items representa cada producto incluido. Esta separación permite que una compra tenga muchas líneas y que cada línea guarde una fotografía del precio y la cantidad en el momento de comprar.")
    add_code(doc, "Order\n  has_many :order_items\n  belongs_to :user, optional: true\n\nOrderItem\n  belongs_to :order\n  belongs_to :product")
    add_heading(doc, "4.2 Compra como invitado", 2)
    add_para(doc, "El vínculo con User es opcional. Si el cliente inició sesión, la orden conserva user_id. Si no inició sesión, user_id queda vacío, pero la orden guarda customer_name, customer_email, customer_phone y delivery_notes. Así se mantiene la trazabilidad sin obligar a registrarse.")
    add_heading(doc, "4.3 Seguridad del stock", 2)
    add_para(doc, "La creación de la orden se realiza dentro de una transacción. Si una validación falla o una operación no se puede completar, la transacción se revierte y no queda una compra a medias ni un descuento de stock incompleto. Esta decisión protege la consistencia de los datos.")

    add_heading(doc, "5. Solicitud de turnos", 1)
    add_para(doc, "El formulario de turnos permite pedir un servicio para una bicicleta. La persona completa nombre, correo, teléfono, fecha, horario y detalle del problema. El modelo Appointment valida que los campos obligatorios estén presentes, que el correo tenga un formato válido, que la fecha no sea anterior al día actual y que el horario pertenezca a los turnos permitidos.")
    add_numbers(doc, [
        "La persona completa el formulario público.",
        "AppointmentsController valida y guarda la solicitud.",
        "AppointmentNotifier arma las notificaciones para el administrador y para el cliente.",
        "En desarrollo, los mensajes se abren en Letter Opener Web para poder revisarlos localmente.",
    ])
    add_callout(doc, "Resultado", "El sistema deja registrada la solicitud y genera dos comunicaciones: una interna para avisar al negocio y otra para confirmar al usuario que su pedido de turno fue recibido.")

    add_heading(doc, "6. Usuarios, inicio de sesión y contraseña", 1)
    add_para(doc, "La entidad User contiene los datos básicos de la cuenta: nombre, correo, contraseña encriptada y rol. Las contraseñas no se guardan en texto plano; Rails utiliza el mecanismo de autenticación definido por el modelo para guardar un digest seguro.")
    add_heading(doc, "6.1 Registro e inicio de sesión", 2)
    add_para(doc, "El visitante puede registrarse, iniciar sesión y cerrar sesión. Luego de registrarse aparece un mensaje de confirmación sin emojis. Las rutas protegidas verifican si existe una sesión activa antes de permitir acciones que requieran identidad.")
    add_heading(doc, "6.2 Recuperación de contraseña", 2)
    add_para(doc, "El usuario solicita el cambio indicando su correo. Si la cuenta existe, UserMailer genera un enlace temporal para definir una nueva contraseña. En desarrollo, el mensaje se puede visualizar en /letter_opener. En un entorno real se cambiaría la entrega local por SMTP u otro proveedor.")

    add_heading(doc, "7. Panel de administración", 1)
    add_para(doc, "El panel concentra las tareas operativas del negocio. El administrador puede mantener el catálogo, cargar imágenes, administrar la clasificación de productos y consultar las compras que realizaron los visitantes o clientes registrados.")
    add_table(doc, ["Área", "Función principal"], [
        ("Productos", "Alta, edición, consulta y baja lógica mediante el campo activo. También permite actualizar precio, stock, descripción, marca, categoría e imagen."),
        ("Marcas", "ABM tabular de marcas. El producto las selecciona desde un selector y no mediante texto libre."),
        ("Categorías", "ABM tabular de categorías. Permite mantener una clasificación consistente del catálogo."),
        ("Compras", "Listado de órdenes y vista de detalle con cliente, contacto, fecha, estado, productos, cantidades, subtotales y total."),
    ], [1900, 7460])
    add_heading(doc, "7.1 Detalle de una compra", 2)
    add_para(doc, "La vista administrativa de una compra está pensada para entender qué pidió cada persona. Muestra los datos de contacto y las líneas del pedido. Incluye además un selector de estado (pendiente, confirmado, cancelado) para que el administrador actualice en qué punto del circuito se encuentra cada compra.")

    add_heading(doc, "8. Base de datos y normalización", 1)
    add_para(doc, "La base de desarrollo es SQLite. Las migraciones crean y modifican la estructura de forma versionada: cada cambio importante queda documentado en db/migrate y puede aplicarse con bundle exec rails db:migrate.")
    add_table(doc, ["Tabla o entidad", "Responsabilidad"], [
        ("users", "Cuentas de clientes y administradores."),
        ("products", "Catálogo, precio, stock, imagen y referencias de clasificación."),
        ("brands", "Listado único de marcas."),
        ("categories", "Listado único de categorías."),
        ("orders", "Encabezado de cada compra, incluyendo compras de invitados."),
        ("order_items", "Productos, cantidades y precios históricos de una orden."),
        ("appointments", "Solicitudes de turnos de servicio."),
        ("custom_quotes", "Solicitudes de consultas o presupuestos personalizados."),
    ], [2300, 7060])
    add_para(doc, "La normalización evita repetir el mismo nombre de marca o categoría en cada producto. El producto mantiene brand_id y category_id como referencia obligatoria a las tablas brands y categories, que almacenan cada nombre una sola vez. Los campos de texto brand y category que existían antes en products se eliminaron por completo: ya no queda ningún dato de marca o categoría duplicado en la tabla de productos.")
    add_callout(doc, "Ventaja", "Si se cambia el nombre de una marca desde el ABM, el catálogo puede mantener una referencia coherente. También se reducen errores de tipeo, como tener una misma marca escrita de dos maneras diferentes.")

    add_heading(doc, "9. Validaciones", 1)
    add_para(doc, "Las validaciones se aplican en el modelo y se complementan con controles en los formularios. El objetivo es que los datos no dependan únicamente de lo que envíe el navegador.")
    add_table(doc, ["Proceso", "Controles principales"], [
        ("Producto", "Nombre obligatorio y con longitud válida; descripción limitada; precio mayor que cero; stock entero no negativo; marca y categoría obligatorias; URL de imagen válida si se informa."),
        ("Compra", "Datos del cliente obligatorios; formato de correo; productos activos; cantidades positivas; stock suficiente."),
        ("Turno", "Nombre, correo, teléfono, fecha y horario; fecha no anterior al día actual; si la fecha es hoy, el horario no puede haber pasado ya; horario dentro de la lista habilitada."),
        ("Presupuesto", "Datos de contacto y mensaje; correo válido; límites de longitud para evitar entradas excesivas."),
        ("Usuario", "Nombre y correo requeridos; correo con formato válido; contraseña con longitud mínima."),
    ], [1900, 7460])
    add_para(doc, "Cuando una validación falla, Rails vuelve al formulario y muestra los errores asociados. Esto evita guardar registros incompletos y ayuda a que la persona corrija exactamente el campo que necesita.")

    add_heading(doc, "10. Correos y Letter Opener", 1)
    add_para(doc, "La aplicación usa Action Mailer, el componente de Rails para construir y enviar correos. Los mailers separan la lógica de preparación del mensaje de la lógica de negocio que dispara el evento.")
    add_table(doc, ["Mailer", "Cuándo se usa"], [
        ("AppointmentMailer", "Nueva solicitud de turno para el administrador y confirmación para el cliente."),
        ("OrderMailer", "Aviso de nueva compra para el administrador y confirmación para el cliente."),
        ("UserMailer", "Recuperación o cambio de contraseña."),
        ("ApplicationMailer", "Configuración base compartida por los demás mailers."),
    ], [2200, 7160])
    add_heading(doc, "10.1 Qué es Letter Opener Web", 2)
    add_para(doc, "Letter Opener es un método de entrega pensado para desarrollo local. En vez de conectarse a Gmail y enviar un correo real por Internet, Rails genera el mensaje y lo guarda localmente. Letter Opener Web ofrece una pantalla dentro de la aplicación para ver esos mensajes renderizados con su diseño HTML.")
    add_callout(doc, "En la práctica", "Con LOCAL_EMAILS=true, cada turno, compra o recuperación de contraseña genera un correo local. Se puede revisar en http://127.0.0.1:3000/letter_opener. Esto permite demostrar el flujo completo sin depender de SMTP ni enviar correos reales.")
    add_heading(doc, "10.2 Por qué se eligió para presentar la aplicación", 2)
    add_bullets(doc, [
        "Evita bloqueos de Gmail, contraseñas de aplicación y problemas de autenticación durante una demostración local.",
        "Permite comprobar el asunto, el destinatario, el diseño y los enlaces de cada correo.",
        "Mantiene los mensajes dentro del entorno de desarrollo y evita enviar pruebas accidentalmente a usuarios reales.",
    ])
    add_heading(doc, "10.3 Cambio a SMTP", 2)
    add_para(doc, "Si se necesitara enviar correos reales, se cambia LOCAL_EMAILS a false, se completan las variables SMTP y se reinicia Rails. Para Gmail se utiliza una contraseña de aplicación, no la contraseña común de la cuenta. En el entorno local actual, Letter Opener es la opción recomendada para probar.")

    add_heading(doc, "11. Integración con Cloudinary", 1)
    add_para(doc, "Cloudinary es un servicio externo para almacenar, transformar y servir imágenes. En el formulario de producto, el administrador selecciona un archivo. El JavaScript admin_product_image_upload.js lo envía directamente a Cloudinary usando el cloud name, un upload preset y una carpeta configurada.")
    add_numbers(doc, [
        "El administrador elige una imagen en el formulario.",
        "El navegador envía el archivo a la API de Cloudinary.",
        "Cloudinary devuelve una secure_url.",
        "La aplicación coloca esa URL en el campo de imagen del producto.",
        "Al guardar, Rails conserva la URL en products.image_url y la vista la utiliza para mostrar la imagen.",
    ])
    add_callout(doc, "Configuración manual", "El upload preset debe estar creado en Cloudinary y configurado como Unsigned. Si aparece Upload preset must be whitelisted for unsigned uploads, hay que corregir el modo del preset o autorizar el preset para cargas sin firma.")
    add_table(doc, ["Variable", "Uso"], [
        ("CLOUDINARY_CLOUD_NAME", "Identifica la cuenta de Cloudinary."),
        ("CLOUDINARY_UPLOAD_PRESET", "Indica la configuración de carga permitida."),
        ("CLOUDINARY_FOLDER", "Carpeta donde se organizan las imágenes de productos."),
    ], [2600, 6760])

    add_heading(doc, "12. Estructura del código", 1)
    add_para(doc, "El proyecto sigue la estructura convencional de Rails. Cada carpeta tiene una responsabilidad clara, lo que permite localizar rápidamente dónde modificar una funcionalidad.")
    add_table(doc, ["Carpeta", "Qué contiene"], [
        ("app/models", "Reglas de negocio, asociaciones y validaciones."),
        ("app/controllers", "Reciben la solicitud, validan permisos, coordinan modelos y eligen la vista."),
        ("app/views", "HTML generado con ERB para cada pantalla."),
        ("app/mailers", "Preparación y envío de correos."),
        ("app/services", "Procesos reutilizables, como notificaciones y entrega de correo."),
        ("app/assets/javascripts", "Interacciones del navegador, incluyendo la carga de imágenes."),
        ("config", "Rutas, ambientes, configuración de correo y ajustes de Rails."),
        ("db/migrate y db/seeds.rb", "Cambios versionados de base de datos y datos iniciales."),
    ], [2600, 6760])
    add_heading(doc, "12.1 Rutas", 2)
    add_para(doc, "config/routes.rb define qué URL apunta a qué controlador y acción. Por ejemplo, resources :products genera las rutas del catálogo y resources :orders, only: %i[index show], module: :admin define el listado y el detalle administrativo de compras.")
    add_code(doc, "GET  /products              -> catálogo público\nGET  /cart                  -> carrito\nGET  /orders/new            -> formulario de compra\nPOST /orders                -> creación de la compra\nGET  /appointments/new      -> solicitud de turno\nGET  /admin/orders           -> compras del administrador\nGET  /letter_opener          -> correos locales")
    add_heading(doc, "12.2 Controladores", 2)
    add_para(doc, "Un controlador recibe parámetros, carga registros, aplica la autorización, llama a los modelos o servicios y responde con una vista o una redirección. La lógica importante no queda únicamente en el HTML: los modelos vuelven a validar la información antes de persistirla.")
    add_heading(doc, "12.3 Servicios", 2)
    add_para(doc, "MailerDeliveryService centraliza la entrega de correos. AppointmentNotifier reúne el envío del correo del turno y, si está configurado, una notificación adicional por WhatsApp. Esta separación evita duplicar la misma lógica dentro de cada controlador.")
    add_code(doc, "# Idea simplificada del flujo\nOrdersController#create\n  -> valida carrito y datos\n  -> crea Order y OrderItems\n  -> descuenta stock\n  -> OrderMailer.order_request.deliver_now\n  -> OrderMailer.order_confirmation.deliver_now\n  -> redirige al detalle")

    add_heading(doc, "13. Variables de entorno e integraciones", 1)
    add_para(doc, "Las credenciales y configuraciones que pueden cambiar entre equipos se guardan en .env, que no debe compartirse ni subirse al repositorio. .env.example funciona como plantilla sin secretos.")
    add_table(doc, ["Grupo", "Variables y propósito"], [
        ("Correos locales", "LOCAL_EMAILS=true para Letter Opener; DEFAULT_FROM_EMAIL y ADMIN_EMAILS para definir remitente y destinatarios."),
        ("SMTP opcional", "SMTP_ADDRESS, SMTP_PORT, SMTP_USERNAME, SMTP_PASSWORD, SMTP_DOMAIN y SMTP_AUTHENTICATION."),
        ("Cloudinary", "CLOUDINARY_CLOUD_NAME, CLOUDINARY_UPLOAD_PRESET y CLOUDINARY_FOLDER."),
        ("WhatsApp opcional", "WHATSAPP_SUPPORT_PHONE, ADMIN_WHATSAPP_TO y WHATSAPP_SUPPORT_URL."),
        ("Webhook opcional", "EMAIL_WEBHOOK_URL y EMAIL_WEBHOOK_TOKEN si se conecta un servicio externo de entrega."),
    ], [2200, 7160])
    add_callout(doc, "Qué hay que hacer manualmente", "Crear el upload preset Unsigned en Cloudinary y completar .env. Para enviar correos reales hay que configurar SMTP; para la presentación local alcanza con LOCAL_EMAILS=true y revisar Letter Opener Web.")

    add_heading(doc, "14. Datos para probar en local", 1)
    add_para(doc, "La semilla de datos crea usuarios de prueba y un catálogo inicial. Estas credenciales son únicamente para el entorno local y deberían cambiarse antes de publicar la aplicación.")
    add_table(doc, ["Usuario", "Correo", "Contraseña", "Uso"], [
        ("Administrador", "admin@megabike.com", "admin12345", "Panel privado y ABM."),
        ("Cliente", "cliente@megabike.com", "cliente12345", "Prueba de login y compra con cuenta."),
    ], [1800, 2650, 2100, 2810])
    add_para(doc, "También se puede probar una compra sin iniciar sesión para demostrar que el checkout de invitado funciona.")

    add_heading(doc, "15. Guion breve para la presentación", 1)
    add_para(doc, "Una demostración ordenada puede seguir este recorrido:")
    add_numbers(doc, [
        "Mostrar la página de inicio y explicar que es el punto de entrada público.",
        "Abrir Productos, filtrar o buscar un artículo y agregarlo al carrito.",
        "Completar una compra como visitante y explicar que la orden se crea sin user_id, pero conserva los datos de contacto.",
        "Entrar a /letter_opener y mostrar el correo de confirmación y el aviso administrativo.",
        "Ingresar al panel con el administrador y mostrar el listado y el detalle de la compra.",
        "Editar un producto, explicar los selectores de marca y categoría y mostrar la validación de precio o stock.",
        "Cargar una imagen con Cloudinary y mencionar que la URL segura queda guardada en el producto.",
        "Solicitar un turno y mostrar los dos correos locales generados.",
        "Cerrar con el flujo de recuperación de contraseña y su correo correspondiente.",
    ])

    add_heading(doc, "16. Comandos y solución de problemas", 1)
    add_table(doc, ["Situación", "Acción"], [
        ("Instalar dependencias", "bundle install"),
        ("Aplicar migraciones", "bundle exec rails db:migrate"),
        ("Cargar datos de prueba", "bundle exec rails db:seed"),
        ("Levantar la aplicación", "bundle exec rails server -b 127.0.0.1 -p 3000"),
        ("Ver correos locales", "Abrir http://127.0.0.1:3000/letter_opener"),
        ("Servidor ya iniciado", "Reutilizar la instancia abierta o detener el proceso Ruby indicado por tmp/pids/server.pid; luego iniciar Rails nuevamente."),
        ("Cloudinary rechaza la foto", "Revisar que CLOUDINARY_UPLOAD_PRESET coincida exactamente y que el preset sea Unsigned."),
        ("No se ven correos reales", "Con LOCAL_EMAILS=true los mensajes no salen a Gmail; se revisan en Letter Opener. Para SMTP hay que cambiar la variable y reiniciar."),
    ], [2600, 6760])
    add_callout(doc, "Detalle de Windows", "Si Rails informa que ya hay un servidor ejecutándose, el archivo tmp/pids/server.pid conserva el PID del proceso. No alcanza con cerrar una pestaña del navegador: hay que detener el proceso Ruby que mantiene Puma o reutilizar el servidor que ya está activo.")

    add_heading(doc, "17. Cierre técnico", 1)
    add_para(doc, "MegaBike integra una experiencia pública de catálogo y servicios con una administración privada y una persistencia relacional. La lógica principal está distribuida de forma clara: los controladores coordinan, los modelos validan y relacionan, los servicios encapsulan procesos reutilizables, los mailers comunican eventos y las vistas presentan la información.")
    add_para(doc, "Para una presentación, los puntos más importantes son: compra sin registro, control de stock dentro de una transacción, panel administrador con detalle de compras, clasificación normalizada de productos, validaciones en todos los procesos, imágenes externas mediante Cloudinary y comprobación local de correos con Letter Opener Web.")
    add_callout(doc, "Alcance actual", "La aplicación registra pedidos y solicitudes, pero no procesa pagos online. Si el proyecto evoluciona, el siguiente paso sería integrar una pasarela de pago y un circuito de estados de pedido separado de la confirmación inicial.", fill="FFF8E8", label_color=GOLD)

    # Avoid orphaning headings at page bottoms.
    for p in doc.paragraphs:
        if p.style.name.startswith("Heading"):
            p.paragraph_format.keep_with_next = True
    doc.save(OUT)
    print(OUT.resolve())


if __name__ == "__main__":
    build()
