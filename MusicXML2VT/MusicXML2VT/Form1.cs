using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Text;
using System.Windows.Forms;
using System.Xml;

namespace MusicXML2VT
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void button1_Click(object sender, EventArgs e)
        {

            DialogResult result = openFileDialog1.ShowDialog();
            System.IO.Stream fileStream;

            if (result == DialogResult.OK)
            {
                string xmlFile = openFileDialog1.FileName;
                // Загрузить XML-файл в XmlDocument.
                XmlDocument doc = new XmlDocument();
                doc.Load(xmlFile);
                // Получить текст описания в метку.
                textBox1.Text = GetChildNodesDescr(doc.ChildNodes, 0);

                //DevExpress.XtraTreeList.Nodes.TreeListNode node = new DevExpress.XtraTreeList.Nodes.TreeListNode();
                
                //DevExpress.XtraTreeList.tre
                //XtraTreeListNode node = 
                //treeList1.AppendNode("dd", null);
                //DevExpress.XtraTreeList.Nodes.
                //treeList1.ExpandAll();

                


            }
            
        }

        private string GetChildNodesDescr(XmlNodeList nodeList, int level)
        {
            StringBuilder str = new StringBuilder("");

            string indent = "\t";
            for (int i = 0; i < level; i++)
                indent += "\t";
            foreach (XmlNode node in nodeList)
            {
                treeView1.Nodes.Add(node.Name);
                switch (node.NodeType)
                {
                    case XmlNodeType.XmlDeclaration:
                        str.AppendLine("XML Declaration:" + node.Name + " " + node.Value);
                        break;
                    case XmlNodeType.Element:
                        str.AppendLine(indent + "Element:" + node.Name);
                        break;
                    case XmlNodeType.Text:
                        str.AppendLine(indent + "- Value:" + node.Value);
                        break;
                    case XmlNodeType.Comment:
                        str.AppendLine(indent + "Comment:" + node.Value);
                        break;
                }
                if (node.Attributes != null)
                {
                    foreach (XmlAttribute attrib in node.Attributes)
                    {
                        str.AppendLine(indent + "- Attribute:" + attrib.Name + " Value:" + attrib.Value);
                    }
                }
                if (node.HasChildNodes)
                    str.Append(GetChildNodesDescr(node.ChildNodes, level + 1));
            }
            return str.ToString();
        }

        //private string GetChildNodesDescr(XmlNodeList nodeList, int level)
        //{
        //    string indent = "";
        //    for (int i = 0; i < level; i++)
        //        indent += "&nbsp; &nbsp; &nbsp;";
        //    StringBuilder str = new StringBuilder("");
        //    foreach (XmlNode node in nodeList)
        //    {
        //        switch (node.NodeType)
        //        {
        //            case XmlNodeType.XmlDeclaration:
        //                str.Append("XML Declaration: <b>");
        //                str.Append(node.Name);
        //                str.Append(" ");
        //                str.Append(node.Value);
        //                str.Append("</b><br />");
        //                break;
        //            case XmlNodeType.Element:
        //                str.Append(indent);
        //                str.Append("Element: <b>");
        //                str.Append(node.Name);
        //                str.Append("</b><br />");
        //                break;
        //            case XmlNodeType.Text:
        //                str.Append(indent);
        //                str.Append(" - Value: <b>");
        //                str.Append(node.Value);
        //                str.Append("</b><br />");
        //                break;
        //            case XmlNodeType.Comment:
        //                str.Append(indent);
        //                str.Append("Comment: <b>");
        //                str.Append(node.Value);
        //                str.Append("</b><br />");
        //                break;
        //        }
        //        if (node.Attributes != null)
        //        {
        //            foreach (XmlAttribute attrib in node.Attributes)
        //            {
        //                str.Append(indent);
        //                str.Append(" - Attribute: <b>");
        //                str.Append(attrib.Name);
        //                str.Append("</b> Value: <b>");
        //                str.Append(attrib.Value);
        //                str.Append("</b><br />");
        //            }
        //        }
        //        if (node.HasChildNodes)
        //            str.Append(GetChildNodesDescr(node.ChildNodes, level + 1));
        //    }
        //    return str.ToString();
        //}

        private void Form1_Load(object sender, EventArgs e)
        {

        }


    
    }
}
