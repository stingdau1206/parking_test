#include "tcpclient.h"
#include <QHostAddress>

TcpClient::TcpClient(QObject *parent) : QObject(parent)
{
    m_socket = new QTcpSocket(this);

    // Connect signals from the socket to our custom slots
    connect(m_socket, &QTcpSocket::connected, this, &TcpClient::onConnected);
    connect(m_socket, &QTcpSocket::disconnected, this, &TcpClient::onDisconnected);
    connect(m_socket, QOverload<QAbstractSocket::SocketError>::of(&QTcpSocket::errorOccurred), this, &TcpClient::onError);
    connect(m_socket, &QTcpSocket::readyRead, this, &TcpClient::onReadyRead);
}

void TcpClient::connectToServer(const QString &ip, quint16 port)
{
    if (m_socket->state() == QAbstractSocket::UnconnectedState)
    {
        m_socket->connectToHost(QHostAddress(ip), port);
    }
}

void TcpClient::disconnectFromServer()
{
    m_socket->disconnectFromHost();
}

void TcpClient::sendMessage(const QString &message)
{
    if (m_socket->state() == QAbstractSocket::ConnectedState && m_socket->isWritable())
    {
        m_socket->write(message.toUtf8());
    }
}

void TcpClient::onConnected()
{
    emit connected();
}

void TcpClient::onDisconnected()
{
    emit disconnected();
}

void TcpClient::onError(QAbstractSocket::SocketError socketError)
{
    Q_UNUSED(socketError);
    emit errorOccurred(m_socket->errorString());
}

void TcpClient::onReadyRead()
{
    QByteArray data = m_socket->readAll();
    emit dataReceived(QString::fromUtf8(data));
}
