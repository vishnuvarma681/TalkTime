package com.chat.backend.controller;

import com.chat.backend.dto.MessageDto;
import com.chat.backend.model.ChatMessage;
import com.chat.backend.model.ChatRoom;
import com.chat.backend.repository.ChatMessageRepository;
import com.chat.backend.repository.ChatRoomRepository;
import com.chat.backend.security.UserPrincipal;
import org.springframework.http.ResponseEntity;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.stream.Collectors;

@RestController
public class ChatController {

    private final ChatRoomRepository chatRoomRepository;
    private final ChatMessageRepository chatMessageRepository;
    private final SimpMessagingTemplate messagingTemplate;

    public ChatController(ChatRoomRepository chatRoomRepository,
                          ChatMessageRepository chatMessageRepository,
                          SimpMessagingTemplate messagingTemplate) {
        this.chatRoomRepository = chatRoomRepository;
        this.chatMessageRepository = chatMessageRepository;
        this.messagingTemplate = messagingTemplate;
    }

    @GetMapping("/api/chat/room/{recipientId}")
    public ResponseEntity<ChatRoom> getOrCreateRoom(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable String recipientId) {
        
        if (principal == null) {
            return ResponseEntity.status(401).build();
        }

        String roomId = ChatRoom.getRoomId(principal.getUid(), recipientId);
        Optional<ChatRoom> existingRoom = chatRoomRepository.findById(roomId);

        if (existingRoom.isPresent()) {
            return ResponseEntity.ok(existingRoom.get());
        }

        ChatRoom newRoom = new ChatRoom(roomId);
        ChatRoom savedRoom = chatRoomRepository.save(newRoom);
        return ResponseEntity.ok(savedRoom);
    }

    @GetMapping("/api/chat/history/{chatRoomId}")
    public ResponseEntity<List<MessageDto>> getChatHistory(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable String chatRoomId) {

        if (principal == null) {
            return ResponseEntity.status(401).build();
        }

        if (!chatRoomId.contains(principal.getUid())) {
            return ResponseEntity.status(403).build();
        }

        List<ChatMessage> messages = chatMessageRepository.findByChatRoomIdOrderByTimestampAsc(chatRoomId);
        List<MessageDto> dtos = messages.stream().map(m -> new MessageDto(
                m.getId(),
                m.getChatRoomId(),
                m.getSenderId(),
                m.getRecipientId(),
                m.getContent(),
                m.getTimestamp(),
                m.getStatus()
        )).collect(Collectors.toList());

        return ResponseEntity.ok(dtos);
    }

    @MessageMapping("/chat")
    public void processMessage(@Payload MessageDto messageDto) {
        String roomId = ChatRoom.getRoomId(messageDto.getSenderId(), messageDto.getRecipientId());
        
        if (!chatRoomRepository.existsById(roomId)) {
            chatRoomRepository.save(new ChatRoom(roomId));
        }

        ChatMessage message = new ChatMessage(
                roomId,
                messageDto.getSenderId(),
                messageDto.getRecipientId(),
                messageDto.getContent()
        );

        ChatMessage savedMessage = chatMessageRepository.save(message);

        MessageDto responseDto = new MessageDto(
                savedMessage.getId(),
                savedMessage.getChatRoomId(),
                savedMessage.getSenderId(),
                savedMessage.getRecipientId(),
                savedMessage.getContent(),
                savedMessage.getTimestamp(),
                savedMessage.getStatus()
        );

        messagingTemplate.convertAndSend("/topic/user/" + responseDto.getRecipientId(), responseDto);
        messagingTemplate.convertAndSend("/topic/user/" + responseDto.getSenderId(), responseDto);

        if ("echo_bot".equals(responseDto.getRecipientId())) {
            CompletableFuture.runAsync(() -> {
                try {
                    Thread.sleep(1000); // 1-second delay to simulate typing

                    String botContent = "Echo: " + responseDto.getContent();
                    ChatMessage botMessage = new ChatMessage(
                            responseDto.getChatRoomId(),
                            "echo_bot",
                            responseDto.getSenderId(),
                            botContent
                    );

                    ChatMessage savedBotMsg = chatMessageRepository.save(botMessage);

                    MessageDto botResponse = new MessageDto(
                            savedBotMsg.getId(),
                            savedBotMsg.getChatRoomId(),
                            savedBotMsg.getSenderId(),
                            savedBotMsg.getRecipientId(),
                            savedBotMsg.getContent(),
                            savedBotMsg.getTimestamp(),
                            savedBotMsg.getStatus()
                    );

                    messagingTemplate.convertAndSend("/topic/user/" + botResponse.getRecipientId(), botResponse);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
        }
    }
}
